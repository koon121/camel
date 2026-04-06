export default function LoadingSkeleton() {
  return (
    <div style={{ borderRadius: 16, overflow: 'hidden', background: 'var(--glass)', border: '1px solid var(--border)' }}>
      <div style={{ aspectRatio: '1', background: 'var(--glass2)', animation: 'shimmer 1.5s infinite' }} />
      <div style={{ padding: '14px 14px 16px' }}>
        <div style={{ height: 10, width: '40%', borderRadius: 4, background: 'var(--glass2)', marginBottom: 8, animation: 'shimmer 1.5s infinite' }} />
        <div style={{ height: 14, width: '80%', borderRadius: 4, background: 'var(--glass2)', marginBottom: 4, animation: 'shimmer 1.5s infinite' }} />
        <div style={{ height: 14, width: '60%', borderRadius: 4, background: 'var(--glass2)', marginBottom: 12, animation: 'shimmer 1.5s infinite' }} />
        <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
          <div style={{ height: 20, width: '35%', borderRadius: 4, background: 'var(--glass2)', animation: 'shimmer 1.5s infinite' }} />
          <div style={{ width: 38, height: 38, borderRadius: 10, background: 'var(--glass2)', animation: 'shimmer 1.5s infinite' }} />
        </div>
      </div>
    </div>
  );
}
