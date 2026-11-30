async function main() {
    const response = await fetch(
        'https://api.github.com/repos/vrcx-team/VRCX/releases/latest',
        { signal: AbortSignal.timeout(30000) }
    );
    if (!response.ok) {
        throw new Error(`GitHub releases API returned HTTP ${response.status}`);
    }

    const release = await response.json();
    if (release.draft || release.prerelease || typeof release.tag_name !== 'string' || !release.tag_name) {
        throw new Error('Expected a stable VRCX release with a tag.');
    }
    console.log(release.tag_name);
}

main().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
