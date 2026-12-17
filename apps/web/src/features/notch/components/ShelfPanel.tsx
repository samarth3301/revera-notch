import { Icon } from "@/components/Icon";
import { useNotch } from "@/features/notch/state/NotchProvider";
import { Panel } from "./Panel";

export function ShelfPanel({ isActive }: { isActive: boolean }) {
  const { state, dispatch } = useNotch();
  return (
    <Panel tab="shelf" isActive={isActive}>
      {state.shelf.length === 0 ? (
        <p className="empty">
          <Icon name="shelf" />
          Drop files here to keep them at hand
        </p>
      ) : (
        <ul className="shelf-items">
          {state.shelf.map((file) => (
            <li key={file.name}>
              <button
                type="button"
                className={`kind-${file.kind}`}
                aria-label={`Take ${file.name} off the shelf`}
                onClick={() => dispatch({ type: "unshelve", file })}
              >
                <span className="thumb" />
                {file.name}
              </button>
            </li>
          ))}
        </ul>
      )}
    </Panel>
  );
}
