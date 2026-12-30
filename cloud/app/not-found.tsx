export default function NotFound() {
  return (
    <main style={{ maxWidth: 640, margin: '0 auto', padding: '64px 24px', lineHeight: 1.6 }}>
      <h1 style={{ fontSize: 32, marginBottom: 8 }}>Page not found</h1>
      <p style={{ marginTop: 0 }}>
        <a href="/home/">About Formea</a> · <a href="/">Open Formea in your browser</a>
      </p>
      <p lang="es">
        <a href="/es/home/">Qué es Formea</a> · <a href="/">Abrir Formea en el navegador</a>
      </p>
    </main>
  )
}
