export const toasts = $state<{ id: number; msg: string }[]>([]);
let n = 0;
export function toast(msg: string) {
  const id = ++n; toasts.push({ id, msg });
  setTimeout(() => { const i = toasts.findIndex((t) => t.id === id); if (i > -1) toasts.splice(i, 1); }, 2600);
}
