// @vitest-environment jsdom
// A tall stroke's name is in its top row, where the kit puts it by the
// stroke's height alone. On a stroke not much longer than it is tall the round
// end cuts that row short, so the stylesheet measures the stroke and has the
// name across the middle instead.

import { readFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { render } from "@testing-library/react";
import { describe, expect, it } from "vitest";

import { Stroke } from "@kieranklaassen/live-mix/react";

const here = dirname(fileURLToPath(import.meta.url));
const css = readFileSync(join(here, "../entrypoints/application.css"), "utf8");

describe("a stroke's name on a stroke not much longer than it is tall", () => {
  it("is placed by the kit by the height alone, in the top row however narrow the stroke", () => {
    const tagOf = (width: number) =>
      render(
        <Stroke width={width} height={88} name="Low drone D" />,
      ).container.querySelector<HTMLElement>(".lm-stroke__tag");
    for (const width of [73, 400]) {
      expect(tagOf(width)?.style.top).toBe("4px");
      // Past the round end of a long stroke: on a narrow one this is past its middle.
      expect(tagOf(width)?.style.left).toBe("38px");
    }
  });

  it("is measured by the stylesheet and laid across the middle, where the stroke is widest", () => {
    expect(/\n {2}\.lm-stroke \{([^}]*)\}/.exec(css)?.[1]).toMatch(
      /container: stroke \/ size;/,
    );
    const narrow =
      /@container stroke \(min-height: 60px\) and \(aspect-ratio < 7 \/ 4\) \{\s*\.lm-stroke__tag \{([^}]*)\}/.exec(
        css,
      )?.[1];
    // The kit's places are written on the element, which only an important rule passes.
    expect(narrow).toMatch(/top: calc\(50% - 7px\) !important;/);
    expect(narrow).toMatch(/left: 6px !important;/);
  });
});
