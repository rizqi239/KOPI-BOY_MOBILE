export default function Home() {
  return (
    <main style={{ padding: "2rem", fontFamily: "sans-serif" }}>
      <h1>KOPI BOY API</h1>
      <p>API endpoint untuk aplikasi Flutter KOPI BOY.</p>
      <ul>
        <li><code>/api/health</code></li>
        <li><code>/api/menu</code></li>
        <li><code>/api/orders</code></li>
        <li><code>/api/expenses</code></li>
      </ul>
    </main>
  );
}
