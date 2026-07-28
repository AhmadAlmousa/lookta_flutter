import { cropImageStyle, readCrop } from '@/lib/crop'

/**
 * One gallery image, framed by the curator's crop when there is one.
 *
 * The provider image is displayed from its own URL; a crop only clips it, so
 * an image without one keeps its intrinsic height exactly as before.
 */
export function ProductImage({
  src,
  alt,
  crop,
}: {
  src: string
  alt: string
  crop: unknown
}) {
  const framing = readCrop(crop)
  return (
    <figure className={framing ? 'cropped-image' : undefined}>
      <img src={src} alt={alt} style={cropImageStyle(framing)} />
    </figure>
  )
}
