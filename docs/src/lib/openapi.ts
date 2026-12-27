import { resolve } from 'node:path';
import { createOpenAPI } from 'fumadocs-openapi/server';

export const openapi = createOpenAPI({
  input: {
    t313dr1v3: resolve(process.cwd(), 'public/openapi.yaml'),
  },
  includeDocument: false,
});
