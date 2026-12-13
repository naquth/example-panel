import { api, guard } from '$lib/api';
import type { Srv } from '$lib/data';
export const load = ({ fetch, depends }) => { depends('app:servers'); return guard(api<Srv[]>('/servers', {}, fetch)).then((servers) => ({ servers })); };
