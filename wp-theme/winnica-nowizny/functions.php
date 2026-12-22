<?php
/**
 * Theme bootstrap.
 */

defined('ABSPATH') || exit;

$winnica_theme_version = wp_get_theme()->get('Version');
define('WINNICA_VERSION', $winnica_theme_version !== '' ? $winnica_theme_version : '1.7.2');
unset($winnica_theme_version);
define('WINNICA_DIR', get_template_directory());
define('WINNICA_URI', get_template_directory_uri());

// Timber 2 is a Composer dependency of the theme, not a WordPress plugin.
$winnica_autoloader = WINNICA_DIR . '/vendor/autoload.php';
if (is_readable($winnica_autoloader)) {
    require_once $winnica_autoloader;
}
unset($winnica_autoloader);

require_once WINNICA_DIR . '/inc/timber-setup.php';
require_once WINNICA_DIR . '/inc/theme-setup.php';
require_once WINNICA_DIR . '/inc/acf-setup.php';
require_once WINNICA_DIR . '/inc/customizer.php';
require_once WINNICA_DIR . '/inc/assets.php';
require_once WINNICA_DIR . '/inc/cpt-wino.php';
require_once WINNICA_DIR . '/inc/redirects.php';
require_once WINNICA_DIR . '/inc/contact-form.php';
require_once WINNICA_DIR . '/inc/smtp.php';
require_once WINNICA_DIR . '/inc/seo.php';
require_once WINNICA_DIR . '/inc/performance.php';
require_once WINNICA_DIR . '/inc/security.php';
require_once WINNICA_DIR . '/inc/monitoring.php';
