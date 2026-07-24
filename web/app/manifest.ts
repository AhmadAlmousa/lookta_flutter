import type { MetadataRoute } from 'next'

export default function manifest(): MetadataRoute.Manifest {
  return {
    name: 'Lookta',
    short_name: 'Lookta',
    description: 'A considered shopping folio.',
    start_url: '/ar',
    display: 'standalone',
    background_color: '#f5f0e6',
    theme_color: '#ef6a51',
  }
}
