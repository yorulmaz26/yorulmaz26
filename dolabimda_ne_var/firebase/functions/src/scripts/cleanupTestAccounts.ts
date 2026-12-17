/**
 * Deletes TEST accounts and all their server data (same path as in-app
 * account deletion). Safety rails:
 *  - only emails listed in the given file AND on an allowed test domain;
 *  - dry run unless --apply;
 *  - non-emulator, non-"demo-" projects need --confirm-project=<exact id>.
 * Usage:
 *   npm run build && node lib/scripts/cleanupTestAccounts.js <projectId> <emails.txt> --domains=example.com [--apply] [--confirm-project=<id>]
 */
import { readFileSync } from 'node:fs';
import { projectAllowed, selectTestAccounts } from '../lib/testAccounts';

async function main(): Promise<void> {
  const [projectId, listFile, ...rest] = process.argv.slice(2);
  const flag = (n: string) => rest.find((a) => a.startsWith(`--${n}=`))?.split('=')[1];
  const apply = rest.includes('--apply');
  if (!projectId || !listFile) throw new Error('usage: <projectId> <emails.txt> --domains=a.com,b.com [--apply]');
  const emulator = !!process.env.FIREBASE_AUTH_EMULATOR_HOST;
  if (!projectAllowed(projectId, flag('confirm-project'), emulator)) {
    throw new Error('refusing: pass --confirm-project=<projectId> for a real project');
  }
  process.env.GCLOUD_PROJECT = projectId;
  const { auth } = await import('../admin');
  const { deleteUserEverywhere } = await import('../account');
  const emails = readFileSync(listFile, 'utf8').split(/\r?\n/);
  const domains = (flag('domains') ?? '').split(',');
  const users = [];
  let page: string | undefined;
  do {
    const r = await auth().listUsers(1000, page);
    users.push(...r.users.map((u) => ({ uid: u.uid, email: u.email })));
    page = r.pageToken;
  } while (page);
  const { selected } = selectTestAccounts(users, emails, domains);
  console.log(`${selected.length} test account(s) matched${apply ? '' : ' (dry run)'}`);
  for (const u of selected) {
    console.log(`${apply ? 'deleting' : 'would delete'} ${u.uid}`);
    if (apply) await deleteUserEverywhere(u.uid);
  }
}

main().catch((e) => { console.error(e instanceof Error ? e.message : e); process.exit(1); });
