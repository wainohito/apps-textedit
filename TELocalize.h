/* TELocalize: translate the text of objects loaded from a gorm.
 *
 * The gorms exist only in English.lproj; after one is loaded, its menus,
 * windows and controls are passed to TELocalize, which replaces each
 * title, label and tooltip by its entry in Localizable.strings. Text that
 * has no entry is left as it is.
 */

#import <AppKit/AppKit.h>

void TELocalize (id object);
