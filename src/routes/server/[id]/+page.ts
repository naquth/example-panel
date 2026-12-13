import { redirect } from '@sveltejs/kit';
export const load = ({ params }) => { throw redirect(307, `/server/${params.id}/console`); };
