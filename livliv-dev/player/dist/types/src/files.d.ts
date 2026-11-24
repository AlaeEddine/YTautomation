import type { LoadOptions } from './base.js';
import type { ModelSource } from './index.js';
/** Original model files for a portable project. Keeps the manifest, metadata and watermark unchanged.
 * A remote folder includes all declared textures and optional files; a failed fetch rejects the export. */
export declare function modelFiles(source: ModelSource, options?: Pick<LoadOptions, 'signal' | 'onProgress'>): Promise<Map<string, Blob>>;
