const { resolve } = require('node:path');
const upstream = require(resolve('electron-builder.config.js'));
const launcher = `${resolve(__dirname, 'vrcx')}=/usr/bin/vrcx`;
const profilePath = '/etc/landguard/rules.d/app.vrcx.yaml';
const profile = `${resolve(__dirname, 'landguard/app.vrcx.yaml')}=${profilePath}`;
const conffile = `--config-files=${profilePath}`;

module.exports = {
    ...upstream,
    extraResources: [
        ...upstream.extraResources,
        { from: 'LICENSE', to: 'LICENSE.VRCX' }
    ],
    linux: {
        ...upstream.linux,
        artifactName: '${name}-${version}-${arch}.${ext}'
    },
    deb: {
        packageCategory: 'utils',
        afterInstall: resolve(__dirname, 'apparmor/postinst'),
        afterRemove: resolve(__dirname, 'apparmor/postrm'),
        fpm: [
            conffile, launcher, profile,
            `${resolve(__dirname, 'apparmor/vrcx.rules')}=/usr/share/vrcx/apparmor.rules`,
            `${resolve(__dirname, 'apparmor/render-profile')}=/usr/share/vrcx/render-apparmor-profile`
        ],
        depends: [
            'apparmor',
            'landguard (>= 0.1.0)',
            'libwayland-client0',
            'libasound2 | libasound2t64',
            'libatk-bridge2.0-0 | libatk-bridge2.0-0t64',
            'libatk1.0-0 | libatk1.0-0t64',
            'libcups2 | libcups2t64',
            'libdrm2',
            'libegl1',
            'libgl1',
            'libgbm1',
            'libgtk-3-0 | libgtk-3-0t64',
            'libicu72 | libicu74 | libicu76',
            'libnotify4',
            'libnss3',
            'libssl3 | libssl3t64',
            'libx11-xcb1',
            'libxcb-dri3-0',
            'libxkbcommon0',
            'libxss1',
            'xdg-utils',
            'zlib1g'
        ]
    },
    rpm: {
        packageCategory: 'Applications/Internet',
        fpm: [conffile, '--rpm-rpmbuild-define=_build_id_links none', launcher, profile],
        depends: [
            'alsa-lib',
            'landguard >= 0.1.0',
            'at-spi2-core',
            'cups-libs',
            'gtk3',
            'libdrm',
            'libglvnd-egl',
            'libglvnd-glx',
            'libicu',
            'libnotify',
            'libX11-xcb',
            'libXScrnSaver',
            'libxkbcommon',
            'libwayland-client',
            'mesa-libgbm',
            'nss',
            'openssl-libs',
            'xdg-utils',
            'zlib-ng-compat'
        ]
    }
};
