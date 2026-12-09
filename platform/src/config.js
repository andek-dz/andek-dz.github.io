// ============================================================
// عندك — Andek · Central config — the ONLY place endpoints live.
// القيم السرية لا توضع هنا أبداً: المفتاح العام (anon) آمن في
// الواجهة لأن RLS يحمي كل البيانات؛ service_role للخادم فقط.
// ============================================================
export const SITE_URL = "https://andek-dz.github.io/";
export const LEGACY_URL = "https://salvadorhm10.github.io/andek/";

export const SUPABASE_URL = "https://ncbdbmughdfylaesjfsq.supabase.co";        // ← يملؤه الياس من مشروعه (docs/SECRETS-CHECKLIST.md)
export const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5jYmRibXVnaGRmeWxhZXNqZnNxIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY3NzYxODgsImV4cCI6MjExMjM1MjE4OH0.vDq24dXgB-VQCInrmlRlUxs_4uOs7Hz5P_Hie3LsfSY";   // ← المفتاح العام فقط
export const MEDIA_PROVIDER = "supabase";   // supabase | cloudinary | s3
export const SUPPORT_PHONE_DISPLAY = "+213 550 00 00 00";  // ← رقم الدعم الرسمي لاحقاً
export const SUPPORT_WHATSAPP = "213550000000";

export const cloudConfigured = () => Boolean(SUPABASE_URL && SUPABASE_ANON_KEY);
