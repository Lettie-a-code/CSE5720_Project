import { createClient } from '@supabase/supabase-js';

const url = import.meta.env.VITE_SUPABASE_URL;
const publishableKey =
    import.meta.env.VITE_SUPABASE_PUBLISHABLE_KEY;

export const isConfigured = Boolean(url && publishableKey);

// The publishable key is safe for frontend use.
// Row Level Security controls database access.
export const supabase = isConfigured
    ? createClient(url, publishableKey)
    : null;