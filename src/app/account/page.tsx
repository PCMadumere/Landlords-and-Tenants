'use client';
import { useState } from 'react';
import Link from 'next/link';
import { signInWithGoogle, type PublicRole } from '@/lib/auth';
export default function AccountPage(){
 const [role,setRole]=useState<PublicRole>('tenant'); const [busy,setBusy]=useState(false); const [error,setError]=useState('');
 async function start(){setBusy(true);setError('');try{await signInWithGoogle(role);}catch(e){setError(e instanceof Error?e.message:'Unable to start Google sign-in.');setBusy(false);}}
 return <main className="shell"><header className="nav"><Link className="logo" href="/">Landlords <span>&</span> Tenants</Link><Link href="/" className="btn">← Back to properties</Link></header><section className="panel"><span className="eyebrow">YOUR ACCOUNT</span><h1>Sign in or create an account</h1><p className="muted">Continue with Google. Choose the account type you are registering for.</p><div className="field"><label htmlFor="role">I am joining as</label><select id="role" value={role} onChange={e=>setRole(e.target.value as PublicRole)}><option value="tenant">Tenant — find accommodation</option><option value="landlord">Landlord — list my property</option><option value="caretaker">Caretaker — manage a property</option></select></div><div className="notice">Google sign-in verifies access to your Google account. It does not prove property ownership or legal identity.</div>{error&&<p className="error" role="alert">{error}</p>}<button className="btn primary" style={{width:'100%',marginTop:18}} disabled={busy} onClick={start}>{busy?'Connecting…':'Continue with Google'}</button><p className="muted" style={{fontSize:12,marginTop:20}}>Admin access is assigned separately by an authorised administrator. It cannot be selected here.</p></section></main>
}
