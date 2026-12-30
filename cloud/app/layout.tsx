import type { ReactNode } from 'react'

export const metadata = {
  title: 'Formea: notebooks, whiteboards and engineering diagrams',
  description: 'Handwritten notebooks, an infinite whiteboard and engineering diagrams in one app, with AI that creates and organises and can always be undone.',
}

export default function RootLayout({ children }: { children: ReactNode }) {
  return (
    <html lang="en">
      <body style={{ fontFamily: 'system-ui, sans-serif', margin: 0, color: '#1d1d1f', background: '#fbfbfd' }}>{children}</body>
    </html>
  )
}
