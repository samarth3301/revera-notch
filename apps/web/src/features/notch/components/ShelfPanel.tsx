import { Icon } from "@/components/Icon";
import { Panel } from "./Panel";

export function ShelfPanel({ isActive }: { isActive: boolean }) {
  return (
    <Panel tab="shelf" isActive={isActive}>
      <p className="empty">
        <Icon name="shelf" />
        Drop files here to keep them at hand
      </p>
    </Panel>
  );
}
