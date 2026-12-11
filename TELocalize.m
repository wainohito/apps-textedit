/* TELocalize: translate the text of objects loaded from a gorm. */

#import "TELocalize.h"

static NSString *
TEString (NSString *s)
{
  if ([s length] == 0)
    return s;
  return [[NSBundle mainBundle] localizedStringForKey: s value: s table: nil];
}

static void
TELocalizeCell (NSCell *cell)
{
  if ([cell isKindOfClass: [NSButtonCell class]])
    {
      NSButtonCell *b = (NSButtonCell *)cell;
      [b setTitle: TEString ([b title])];
      if ([[b alternateTitle] length] > 0)
        [b setAlternateTitle: TEString ([b alternateTitle])];
    }
  else if ([cell isKindOfClass: [NSTextFieldCell class]]
           && ![cell isEditable] && [cell type] == NSTextCellType)
    [cell setStringValue: TEString ([cell stringValue])];
}

static void
TELocalizeMenu (NSMenu *menu)
{
  NSEnumerator *e = [[menu itemArray] objectEnumerator];
  NSMenuItem *item;

  [menu setTitle: TEString ([menu title])];
  while ((item = [e nextObject]) != nil)
    {
      if ([item isSeparatorItem])
        continue;
      [item setTitle: TEString ([item title])];
      if ([item hasSubmenu])
        TELocalizeMenu ([item submenu]);
    }
}

static void
TELocalizeView (NSView *view)
{
  NSEnumerator *e;
  id sub;

  if ([[view toolTip] length] > 0)
    [view setToolTip: TEString ([view toolTip])];

  if ([view isKindOfClass: [NSPopUpButton class]])
    {
      NSPopUpButton *p = (NSPopUpButton *)view;
      NSInteger i;

      for (i = 0; i < [p numberOfItems]; i++)
        [[p itemAtIndex: i] setTitle: TEString ([[p itemAtIndex: i] title])];
      [p synchronizeTitleAndSelectedItem];
    }
  else if ([view isKindOfClass: [NSMatrix class]])
    {
      e = [[(NSMatrix *)view cells] objectEnumerator];
      while ((sub = [e nextObject]) != nil)
        TELocalizeCell (sub);
    }
  else if ([view isKindOfClass: [NSControl class]])
    {
      if ([(NSControl *)view cell] != nil)
        TELocalizeCell ([(NSControl *)view cell]);
    }
  else if ([view isKindOfClass: [NSBox class]])
    [(NSBox *)view setTitle: TEString ([(NSBox *)view title])];
  else if ([view isKindOfClass: [NSTabView class]])
    {
      e = [[(NSTabView *)view tabViewItems] objectEnumerator];
      while ((sub = [e nextObject]) != nil)
        {
          [sub setLabel: TEString ([sub label])];
          TELocalizeView ([sub view]);
        }
    }

  if ([view isKindOfClass: [NSTableView class]])
    {
      e = [[(NSTableView *)view tableColumns] objectEnumerator];
      while ((sub = [e nextObject]) != nil)
        {
          NSCell *h = [sub headerCell];
          [h setStringValue: TEString ([h stringValue])];
        }
    }

  e = [[view subviews] objectEnumerator];
  while ((sub = [e nextObject]) != nil)
    TELocalizeView (sub);
}

void
TELocalize (id object)
{
  if (object == nil)
    return;
  if ([object isKindOfClass: [NSMenu class]])
    TELocalizeMenu (object);
  else if ([object isKindOfClass: [NSWindow class]])
    {
      [object setTitle: TEString ([object title])];
      TELocalizeView ([object contentView]);
    }
  else if ([object isKindOfClass: [NSView class]])
    TELocalizeView (object);
}
