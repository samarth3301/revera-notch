"use client";

import { useEffect, useState } from "react";

const LABELS = { idle: "Copy", copied: "Copied", failed: "Couldn't copy" };

export function CopyButton({ text }: { text: string }) {
  const [status, setStatus] = useState<keyof typeof LABELS>("idle");

  useEffect(() => {
    if (status === "idle") return;
    const timeout = setTimeout(() => setStatus("idle"), 2000);
    return () => clearTimeout(timeout);
  }, [status]);

  const copy = () =>
    navigator.clipboard.writeText(text).then(
      () => setStatus("copied"),
      () => setStatus("failed"),
    );

  return (
    <button type="button" className="pill" aria-live="polite" onClick={copy}>
      {LABELS[status]}
    </button>
  );
}
