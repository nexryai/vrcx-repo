const { readFile, writeFile } = require('node:fs/promises');
const { createRequire } = require('node:module');
const { resolve } = require('node:path');
const { Arch, Platform, build } = createRequire(resolve('package.json'))('electron-builder');

async function main() {
    await build({
        config: require('./electron-builder.config.cjs'),
        publish: 'never',
        targets: Platform.LINUX.createTarget(['deb', 'rpm'], Arch.x64),
        async effectiveOptionComputed([, desktopPath]) {
            const entry = await readFile(desktopPath, 'utf8');
            const desktop = entry.replace(/^Exec=.*$/m, 'Exec=/usr/bin/landguard app.vrcx -- %U');
            if (desktop === entry) {
                throw new Error('Generated VRCX desktop entry has no Exec key');
            }
            await writeFile(desktopPath, desktop);
            return false;
        }
    });
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
