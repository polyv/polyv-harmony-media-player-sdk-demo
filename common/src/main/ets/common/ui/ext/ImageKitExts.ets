import fs from '@ohos.file.fs';
import { image } from '@kit.ImageKit';

export async function readFileAsPixelMap(url: string): Promise<PixelMap | null> {
  try {
    if (!await fs.access(url)) {
      return null
    }
    const file: fs.File = await fs.open(url, fs.OpenMode.READ_ONLY)
    let buffer: ArrayBuffer
    try {
      const size: number = (await fs.stat(file.fd)).size
      buffer = new ArrayBuffer(size)
      await fs.read(file.fd, buffer)
    } finally {
      await fs.close(file)
    }
    const imageSource: image.ImageSource = image.createImageSource(buffer)
    try {
      const options: image.DecodingOptions = {
        desiredPixelFormat: image.PixelMapFormat.RGB_565
      }
      return await imageSource.createPixelMap(options)
    } finally {
      await imageSource.release()
    }
  } catch (e) {
    return null
  }
}
