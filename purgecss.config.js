// PurgeCSS config — removes unused Bulma/utilities from the compiled CSS
// after Jekyll writes _site. Invoked by jekyll-theme-flow's purgecss hook
// at post_write (priority 15, before fingerprint/compress passes).
// A site can substitute its own via `purgecss.config` in _config.yml.
const path = require('path');
const siteDest = path.resolve(process.env.JEKYLL_THEME_FLOW_PURGECSS_DEST || '_site');
//
// Safelist rationale — only classes injected by JS at runtime (never in
// static HTML), NOT broad prefixes like is-*/has-* which match half of Bulma:
//   is-active / is-hidden / is-clipped  — navbar burger, dropdowns, modals
//   client-search-* / flow-search-*     — search results rendered by JS
//   x-*                                 — Alpine directives kept as classes
module.exports = {
    content: [path.join(siteDest, '**/*.html')],
    // Only purge compiled CSS in the output directory. A wider glob copies
    // vendor CSS from assets/vendor into assets/css without updating its URL.
    css: [path.join(siteDest, 'assets/css/*.css')],
    output: path.join(siteDest, 'assets/css'),
    safelist: {
        standard: [
            'is-active',
            'is-hidden',
            'is-clipped',
            'is-loading',
            'navbar-burger',
            'navbar-menu',
            'navbar-dropdown',
            'navbar-item',
            'has-dropdown',
            'has-dropdown-up',
            'is-hoverable',
            /^client-search/,
            /^flow-search/,
            /^x-/,
            'no-js',
            'js',
        ],
    },
    // Webfont @font-face is only referenced through CSS variables, which
    // PurgeCSS cannot trace — keep font-face rules unconditionally.
    fontFace: false,
    variables: false,
    keyframes: false,
    rejected: false,
}
