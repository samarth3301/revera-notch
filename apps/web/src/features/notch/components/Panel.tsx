import type { ReactNode } from "react";
import type { NotchTab } from "@/features/notch/state/notch-state";

type PanelProps = { tab: NotchTab; isActive: boolean; children: ReactNode };

export function Panel({ tab, isActive, children }: PanelProps) {
  return (
    <div
      id={`panel-${tab}`}
      className={`panel ${tab} ${isActive ? "active" : ""}`}
      role="tabpanel"
      aria-labelledby={`tab-${tab}`}
    >
      {children}
    </div>
  );
}
