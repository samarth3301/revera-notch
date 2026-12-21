"use client";

import { useEffect, useRef, useState } from "react";

export type Change = {
  kind: "new" | "improved" | "fixed" | "updated";
  items: string[];
};

export type Release = {
  version: string;
  date: string;
  title: string;
  summary: string;
  changes: Change[];
};

const LABEL: Record<Change["kind"], string> = {
  new: "New",
  improved: "Improved",
  fixed: "Fixed",
  updated: "Updated",
};

type Filter = Change["kind"] | "all";

export function Timeline({ releases }: { releases: Release[] }) {
  const [filter, setFilter] = useState<Filter>("all");
  const ref = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const root = ref.current;
    if (!root) return;
    root.dataset.ready = "true";
    const observer = new IntersectionObserver(
      (entries) => {
        for (const entry of entries) {
          if (entry.isIntersecting) {
            entry.target.classList.add("in");
            observer.unobserve(entry.target);
          }
        }
      },
      { rootMargin: "0px 0px -10% 0px", threshold: 0.1 },
    );
    for (const el of root.querySelectorAll(".release")) observer.observe(el);
    return () => observer.disconnect();
  }, []);

  const kinds = Array.from(
    new Set(releases.flatMap((r) => r.changes.map((c) => c.kind))),
  );

  const choose = (next: Filter) => {
    setFilter(next);
    for (const el of ref.current?.querySelectorAll(".release") ?? [])
      el.classList.add("in");
  };

  return (
    <>
      <div className="filters">
        <button
          type="button"
          aria-pressed={filter === "all"}
          onClick={() => choose("all")}
        >
          All
        </button>
        {kinds.map((kind) => (
          <button
            key={kind}
            type="button"
            aria-pressed={filter === kind}
            onClick={() => choose(kind)}
          >
            {LABEL[kind]}
          </button>
        ))}
      </div>

      <div className="timeline" ref={ref}>
        {releases.map((release) => {
          const matches =
            filter === "all" || release.changes.some((c) => c.kind === filter);
          return (
            <article
              className="release"
              key={release.version}
              hidden={!matches}
            >
              <div className="release-meta">
                <span className="version">{release.version}</span>
                <p className="date">{release.date}</p>
              </div>
              <div className="release-rail">
                <span />
              </div>
              <div className="release-body">
                <h2>{release.title}</h2>
                <p className="summary">{release.summary}</p>
                {release.changes.map((change) => (
                  <div
                    className={`change-group${filter !== "all" && filter !== change.kind ? " dim" : ""}`}
                    key={change.kind}
                  >
                    <span className={`tag ${change.kind}`}>
                      {LABEL[change.kind]}
                    </span>
                    <ul>
                      {change.items.map((item) => (
                        <li key={item}>{item}</li>
                      ))}
                    </ul>
                  </div>
                ))}
              </div>
            </article>
          );
        })}
      </div>
    </>
  );
}
