const { resolve } = require('node:path');
const upstream = require(resolve('electron-builder.config.js'));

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
        depends: [
            'libasound2 | libasound2t64',
            'libatk-bridge2.0-0 | libatk-bridge2.0-0t64',
            'libatk1.0-0 | libatk1.0-0t64',
            'libcups2 | libcups2t64',
            'libdrm2',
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
        fpm: ['--rpm-rpmbuild-define=_build_id_links none'],
        depends: [
            'alsa-lib',
            'at-spi2-core',
            'cups-libs',
            'gtk3',
            'libdrm',
            'libicu',
            'libnotify',
            'libX11-xcb',
            'libXScrnSaver',
            'libxkbcommon',
            'mesa-libgbm',
            'nss',
            'openssl-libs',
            'xdg-utils',
            'zlib-ng-compat'
        ]
    }
};
