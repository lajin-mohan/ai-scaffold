/**
 * Doctor check for scripts/verify, the project's check contract (item 87).
 * It reads the file and never runs it: doctor reports configuration only.
 */

import path from 'path';
import fs from 'fs-extra';

export const VERIFY_REL = 'scripts/verify';

// The generic profile ships this line until the team configures the script.
const UNCONFIGURED_MARKER = 'no checks configured for this project';

export async function checkVerifyScript(target) {
  const name = `Check script configured (${VERIFY_REL})`;
  let content;
  try {
    content = await fs.readFile(path.join(target, VERIFY_REL), 'utf8');
  } catch (error) {
    if (error.code !== 'ENOENT') {
      return { name, passed: false, severity: 'medium', message: `${VERIFY_REL} could not be read (${error.code}).` };
    }
    return {
      name,
      passed: false,
      severity: 'medium',
      message: `No ${VERIFY_REL}: commits and CI share no check. Add one that runs this project's checks; \`ais create\` ships a default per profile.`,
    };
  }
  if (content.includes(UNCONFIGURED_MARKER)) {
    return {
      name,
      passed: false,
      severity: 'medium',
      message: `${VERIFY_REL} is not configured yet and exits 2: pre-commit only warns and checks nothing until it runs this project's checks.`,
    };
  }
  return { name, passed: true, severity: 'medium' };
}
