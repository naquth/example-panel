import { api, guard } from '$lib/api';
import type { Me, Srv } from '$lib/data';
export const load = ({ fetch, params }) =>
  guard(Promise.all([api<Me>('/me', {}, fetch), api<Srv>(`/servers/${params.id}`, {}, fetch)])).then(([me, server]) => ({ me, server }));
