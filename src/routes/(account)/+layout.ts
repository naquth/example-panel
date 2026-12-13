import { api, guard } from '$lib/api';
import type { Me } from '$lib/data';
export const load = ({ fetch }) => guard(api<Me>('/me', {}, fetch)).then((me) => ({ me }));
