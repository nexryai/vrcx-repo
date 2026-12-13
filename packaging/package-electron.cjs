const { appendFile, readFile, writeFile } = require('node:fs/promises');
const { createRequire } = require('node:module');
const { resolve } = require('node:path');
const { Arch, Platform, build } = createRequire(resolve('package.json'))('electron-builder');

async function main() {
    await build({
        config: require('./electron-builder.config.cjs'),
        publish: 'never',
        targets: Platform.LINUX.createTarget(['deb', 'rpm'], Arch.x64),
        async effectiveOptionComputed([args, desktopPath]) {
            const entry = await readFile(desktopPath, 'utf8');
            const desktop = entry.replace(/^Exec=.*$/m, 'Exec=/usr/bin/vrcx %U');
            if (desktop === entry) {
                throw new Error('Generated VRCX desktop entry has no Exec key');
            }
            await writeFile(desktopPath, desktop);
            // Package extraction can leave the directory newer than its cache.
            // GTK ignores stale caches and would invoke Glycin inside Landguard.
            const index = args.indexOf('--after-install');
            if (index < 0) {
                throw new Error('Missing FPM post-install script');
            }
            const theme = '/opt/VRCX/resources/titlebar/icons/Adwaita';
            await appendFile(args[index + 1], `\ntouch -r ${theme}/icon-theme.cache ${theme}\n`);
            return false;
        }
    });
}

main().catch((error) => {
    console.error(error);
    process.exitCode = 1;
});
