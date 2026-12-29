export const FONT = 'system-ui, -apple-system, "Helvetica Neue", sans-serif';
let ctx: CanvasRenderingContext2D | null = null;
// How wide a line of text is, in pixels. Only in the browser.
export const wide = (s: string, size: number, weight: number, spacing = 0) => {
  ctx ??= document.createElement('canvas').getContext('2d')!;
  ctx.font = `${weight} ${size}px ${FONT}`; ctx.letterSpacing = `${spacing}px`;
  return ctx.measureText(s).width;
};
