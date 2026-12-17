import { REPOSITORY_URL } from "@/lib/links";

export function Footer() {
  return (
    <footer>
      <span>Revera is open under the MIT license.</span>
      <a href={REPOSITORY_URL}>Source on GitHub</a>
    </footer>
  );
}
