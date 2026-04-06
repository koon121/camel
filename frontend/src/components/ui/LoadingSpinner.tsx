export default function LoadingSpinner({ size = 40 }: { size?: number }) {
  return (
    <div className="flex items-center justify-center py-16">
      <div
        className="rounded-full border-4 animate-spin"
        style={{
          width: size,
          height: size,
          borderColor: 'var(--theme-border)',
          borderTopColor: 'var(--theme-accent)',
        }}
      />
    </div>
  );
}
