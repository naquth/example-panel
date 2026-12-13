<script lang="ts">
  const P: Record<string, string> = {
    servers: 'M4 4h16v6H4z|M4 14h16v6H4z|M8 7h.01|M8 17h.01', key: 'M14 10a4 4 0 1 0-3 3.9L11 15l2 2 2-2 2 2 3-3-5-5z', ssh: 'M4 5h16v14H4z|M8 10l3 2-3 2|M13 15h3',
    settings: 'M12 15a3 3 0 1 0 0-6 3 3 0 0 0 0 6z|M12 2v3|M12 19v3|M2 12h3|M19 12h3|M5 5l2 2|M17 17l2 2|M19 5l-2 2|M7 17l-2 2',
    console: 'M4 17l6-6-6-6|M12 19h8', files: 'M3 7a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2v9a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z',
    database: 'M4 6c0-1.7 3.6-3 8-3s8 1.3 8 3-3.6 3-8 3-8-1.3-8-3z|M4 6v6c0 1.7 3.6 3 8 3s8-1.3 8-3V6|M4 12v6c0 1.7 3.6 3 8 3s8-1.3 8-3v-6',
    backups: 'M12 3v12|M7 10l5 5 5-5|M5 21h14', network: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z|M3 12h18|M12 3c3 3 3 15 0 18|M12 3c-3 3-3 15 0 18',
    users: 'M9 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8z|M2 21v-1a6 6 0 0 1 12 0v1|M17 4a4 4 0 0 1 0 7|M22 21v-1a6 6 0 0 0-4-5.6', startup: 'M13 2 4 14h7l-1 8 9-12h-7z',
    schedule: 'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18z|M12 7v5l3 2', activity: 'M3 12h4l3-8 4 16 3-8h4', software: 'M12 3l9 5v8l-9 5-9-5V8z|M3 8l9 5 9-5|M12 13v8',
    search: 'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14z|M16 16l5 5', sidebar: 'M4 5h16v14H4z|M9 5v14', sun: 'M12 8a4 4 0 1 0 0 8 4 4 0 0 0 0-8z|M12 2v2|M12 20v2|M2 12h2|M20 12h2|M5 5l1.5 1.5|M17.5 17.5L19 19|M19 5l-1.5 1.5|M6.5 17.5L5 19',
    plus: 'M12 5v14|M5 12h14', trash: 'M4 7h16|M9 7V4h6v3|M6 7l1 13h10l1-13', file: 'M6 3h8l4 4v14H6z', down: 'M6 9l6 6 6-6', play: 'M6 4l14 8-14 8z', restart: 'M20 12a8 8 0 1 1-3-6.2|M20 4v5h-5', stop: 'M6 6h12v12H6z', filter: 'M3 5h18l-7 8v6l-4-2v-4z',
    copy: 'M9 9h11v11H9z|M5 15V5h10', list: 'M4 6h16|M4 12h16|M4 18h16', grid: 'M4 4h6v6H4z|M14 4h6v6h-6z|M4 14h6v6H4z|M14 14h6v6h-6z', arrow: 'M12 5v14|M6 13l6 6 6-6'
  };
  let { name, size = 18 }: { name: string; size?: number } = $props();
</script>
<svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">{#each (P[name] ?? '').split('|') as d}<path {d} />{/each}</svg>
