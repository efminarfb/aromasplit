import type { Metadata } from 'next';
import './globals.css';
export const metadata: Metadata = {
  title: 'Aromasplit — Discover More. Wear Your Scent.',
  description: 'Explore original fragrances and thoughtfully prepared perfume decants in Bangladesh.',
  metadataBase: new URL('https://aromasplit.example'),
  openGraph: { title: 'Aromasplit', description: 'Discover More. Wear Your Scent.', type: 'website' }
};
export default function RootLayout({ children }: Readonly<{children: React.ReactNode}>) {
  return <html lang="en"><body>{children}</body></html>;
}
