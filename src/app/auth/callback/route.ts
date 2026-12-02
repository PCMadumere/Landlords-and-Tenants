import { NextResponse } from 'next/server';
import { createClient } from '@/utils/supabase/server';
const roles = ['tenant', 'landlord', 'caretaker'] as const;
type Role = typeof roles[number];
export async function GET(request: Request) {
  const url = new URL(request.url);
  const code = url.searchParams.get('code');
  const requested = url.searchParams.get('role');
  const role: Role = roles.includes(requested as Role) ? requested as Role : 'tenant';
  if (!code) return NextResponse.redirect(new URL('/account?error=authentication_failed', url.origin));
  const supabase = await createClient();
  const { error } = await supabase.auth.exchangeCodeForSession(code);
  if (error) return NextResponse.redirect(new URL('/account?error=authentication_failed', url.origin));
  // The database function only sets a role on first selection; it cannot change an existing role.
  const { error: roleError } = await supabase.rpc('set_my_initial_role', { requested_role: role });
  if (roleError) console.error('Initial role selection:', roleError.message);
  return NextResponse.redirect(new URL('/dashboard', url.origin));
}
