export function Wallpaper() {
  return (
    <div className="wallpaper" aria-hidden="true">
      <div className="sun" />
      <svg
        className="ridges"
        viewBox="0 0 1440 420"
        preserveAspectRatio="none"
        role="presentation"
      >
        <path
          className="far"
          d="M0 190C120 150 210 60 340 78s190 112 320 92 170-120 300-112 180 96 290 88 130-60 190-74v348H0Z"
        />
        <path
          className="mid"
          d="M0 250c90-10 170-72 290-60s200 90 330 80 210-96 340-84 160 78 270 74 150-44 210-58v218H0Z"
        />
        <path
          className="near"
          d="M0 330c140-44 260-60 400-34s240 54 380 34 220-58 360-44 200 46 300 34v100H0Z"
        />
      </svg>
    </div>
  );
}
