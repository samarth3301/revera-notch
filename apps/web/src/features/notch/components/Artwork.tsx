export function Artwork() {
  return (
    <div className="art" aria-hidden="true">
      <svg viewBox="0 0 100 100" role="presentation">
        <defs>
          <linearGradient id="art-sky" x1="0" y1="0" x2="0" y2="1">
            <stop stopColor="#5b4fa0" />
            <stop offset=".65" stopColor="#ffab73" />
          </linearGradient>
        </defs>
        <rect width="100" height="100" fill="url(#art-sky)" />
        <circle cx="66" cy="40" r="13" fill="#fff3d6" />
        <path d="M0 62c18-14 32-16 48-6s34 8 52-6v50H0Z" fill="#8a4a86" />
        <path d="M0 78c22-12 40-8 56-2s30 4 44-4v28H0Z" fill="#3c2a63" />
      </svg>
    </div>
  );
}
