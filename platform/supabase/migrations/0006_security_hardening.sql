-- =====================================================================
-- Andek — Migration 0006: security hardening (idempotent, re-runnable)
--  • Performance indexes for the hottest query paths
--  • Money-safety CHECK constraints (defense in depth under the ledger)
--  • Server-side rate limiting (fixed-window counters per bucket+key)
--  • Complaint status changes are written to the immutable audit log
-- =====================================================================

-- ---------- indexes (idempotent) ----------
create index if not exists idx_orders_buyer_status   on public.orders (buyer_id, status, created_at desc);
create index if not exists idx_orders_store_status   on public.orders (store_id, status, created_at desc);
create index if not exists idx_orders_courier_status on public.orders (courier_id, status, created_at desc);
create index if not exists idx_orders_created        on public.orders (created_at desc);
create index if not exists idx_complaints_status     on public.complaints (status, created_at desc);
create index if not exists idx_notifications_unread  on public.notifications (user_id, created_at desc) where is_read = false;
create index if not exists idx_support_unread        on public.support_messages (created_at desc) where is_read = false;
create index if not exists idx_audit_entity          on public.audit_log (entity, entity_id, created_at desc);
create index if not exists idx_reviews_product       on public.reviews (product_id, created_at desc);

-- ---------- money-safety checks ----------
-- Verified during the 0006 audit: 0001 already enforces these inline
-- (products.price_dzd >= 0, old_price_dzd >= 0, orders.subtotal_dzd /
-- delivery_fee_dzd / total_dzd >= 0, order_items.qty > 0 and
-- price_snapshot >= 0). No duplicate constraints are added here.

-- ---------- rate limiting ----------
create table if not exists public.rate_limits (
  bucket      text not null,
  key         text not null,
  window_start timestamptz not null,
  hits        int not null default 0,
  primary key (bucket, key, window_start)
);
alter table public.rate_limits enable row level security;
-- No client policies at all: only security-definer functions touch this table.

create or replace function public.rate_limit_hit(
  p_bucket text, p_key text, p_max int, p_window_seconds int
) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  w timestamptz := date_trunc('second', now()) - make_interval(secs => extract(epoch from now())::int % p_window_seconds);
  n int;
begin
  insert into public.rate_limits (bucket, key, window_start, hits)
  values (p_bucket, p_key, w, 1)
  on conflict (bucket, key, window_start)
  do update set hits = public.rate_limits.hits + 1
  returning hits into n;
  return n <= p_max;
end $$;

comment on function public.rate_limit_hit is
  'Returns true while the caller is within p_max hits per fixed window. Use in Edge Functions / RPCs for login, tracking, contact, complaints.';

-- ---------- complaint status audit ----------
create or replace function public.trg_complaint_audit()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if (tg_op = 'UPDATE' and old.status is distinct from new.status) then
    insert into public.audit_log (actor_id, action, entity, entity_id, details)
    values (auth.uid(), 'complaint.status_changed', 'complaint', new.ref,
            jsonb_build_object('from', old.status, 'to', new.status));
  end if;
  return new;
end $$;

drop trigger if exists complaints_audit on public.complaints;
create trigger complaints_audit
  after update on public.complaints
  for each row execute function public.trg_complaint_audit();
