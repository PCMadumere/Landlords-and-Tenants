import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = { title: 'Landlords and Tenants', description: 'Find accommodation, list properties and arrange property viewings.' };
export default function RootLayout({ children }: Readonly<{ children: React.ReactNode }>) { return <html lang="en"><body>{children}</body></html>; }
