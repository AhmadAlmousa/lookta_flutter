import type { CSSProperties } from 'react'

/**
 * A curator's framing of a provider image, stored as fractions.
 *
 * Lookta never re-hosts or re-encodes an AliExpress image. A crop is recorded
 * in `product_media.crop_metadata` and applied when the image is displayed, so
 * these fractions are the whole of it.
 */
export interface MediaCrop {
  x: number
  y: number
  width: number
  height: number
}

function isFraction(value: unknown): value is number {
  return typeof value === 'number' && Number.isFinite(value) &&
    value >= 0 && value <= 1
}

/**
 * Reads a stored crop, returning null for anything that would frame wrongly.
 *
 * A whole-image record is null too, so a caller only ever holds a crop that
 * actually changes the framing. Mirrors `MediaCrop.fromJson` in the Flutter
 * client, which is the other reader of the same column.
 */
export function readCrop(value: unknown): MediaCrop | null {
  if (!value || typeof value !== 'object') return null
  const { x, y, width, height } = value as Record<string, unknown>
  if (!isFraction(x) || !isFraction(y) || !isFraction(width) ||
      !isFraction(height)) {
    return null
  }
  if (width <= 0 || height <= 0 || x + width > 1 || y + height > 1) return null
  if (width >= 1 && height >= 1) return null
  return { x, y, width, height }
}

/**
 * Styles for an `<img>` that should show only [crop] of its source.
 *
 * The image is sized larger than its container in inverse proportion to the
 * crop and offset so the chosen region lands inside it. The container needs
 * `overflow: hidden` and `position: relative`, which `.cropped-image` provides.
 */
export function cropImageStyle(crop: MediaCrop | null): CSSProperties {
  if (!crop) return {}
  return {
    position: 'absolute',
    width: `${100 / crop.width}%`,
    height: `${100 / crop.height}%`,
    left: `${(-crop.x / crop.width) * 100}%`,
    top: `${(-crop.y / crop.height) * 100}%`,
    maxWidth: 'none',
    objectFit: 'cover',
  }
}
