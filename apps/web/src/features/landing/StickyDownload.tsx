"use client";

import Image from "next/image";
import { useEffect, useState } from "react";
import { DOWNLOAD_URL } from "@/lib/links";

export function StickyDownload() {
  const [show, setShow] = useState(false);

  useEffect(() => {
    const update = () => {
      const nearEnd =
        window.scrollY + window.innerHeight >
        document.documentElement.scrollHeight - 900;
      setShow(window.scrollY > window.innerHeight * 0.9 && !nearEnd);
    };
    update();
    window.addEventListener("scroll", update, { passive: true });
    return () => window.removeEventListener("scroll", update);
  }, []);

  return (
    <a
      className="sticky-dl"
      href={DOWNLOAD_URL}
      download
      data-show={show}
      tabIndex={show ? 0 : -1}
    >
      <Image src="/logo.png" alt="" width={28} height={28} />
      <span>
        <b>Revera</b>
        Free for Mac
      </span>
      <em>Download</em>
    </a>
  );
}
