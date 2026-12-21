"use client";

import Image from "next/image";

import { useEffect, useState } from "react";
import { useNotch } from "@/features/notch/state/NotchProvider";

export function NotchGreeter() {
  const { state, dispatch, notchRef } = useNotch();
  const [met, setMet] = useState(false);

  useEffect(() => {
    if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) return;
    const open = window.setTimeout(() => dispatch({ type: "open" }), 1800);
    const close = window.setTimeout(() => {
      if (!notchRef.current?.matches(":hover")) dispatch({ type: "close" });
    }, 4200);
    return () => {
      window.clearTimeout(open);
      window.clearTimeout(close);
    };
  }, [dispatch, notchRef]);

  useEffect(() => {
    const el = notchRef.current;
    if (!el) return;
    const meet = () => setMet(true);
    el.addEventListener("pointerenter", meet, { once: true });
    return () => el.removeEventListener("pointerenter", meet);
  }, [notchRef]);

  return (
    <p className="greeter" data-hidden={met || state.isOpen} aria-hidden="true">
      <Image src="/logo.png" alt="" width={22} height={22} />
      Psst, I&apos;m the real thing. Hover me.
    </p>
  );
}
