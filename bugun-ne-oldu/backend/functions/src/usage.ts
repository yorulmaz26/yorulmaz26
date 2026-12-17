/** Storage nesne adından sahibi çıkarır: users/{uid}/media/{name}. */
export function ownerOfMediaPath(name: string | undefined): string | null {
  const m = /^users\/([^/]+)\/media\/[^/]+$/.exec(name ?? "");
  return m ? m[1] : null;
}
