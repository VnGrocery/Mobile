import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vngrocery/data/models.dart';
import 'package:vngrocery/features/activity/activity_copy.dart';

ActivityEvent _event(String action, {String status = ''}) => ActivityEvent(
  eventId: 'e1',
  action: action,
  status: status,
  resourceType: '',
  resourceId: '',
  sequence: 1,
  createdAt: DateTime.utc(2026, 9, 26),
);

void main() {
  test('an edit and a deletion do not share an icon', () {
    expect(
      ActivityCopy.icon(_event('product.updated')),
      isNot(ActivityCopy.icon(_event('product.deleted'))),
    );
    expect(ActivityCopy.icon(_event('product.updated')), Icons.edit_outlined);
    expect(ActivityCopy.icon(_event('shop.deleted')), Icons.delete_outline);
  });

  test('the verb decides, so an unknown entity still gets its icon', () {
    // Nothing writes this action today; the point is that a future one lands
    // on the edit glyph instead of the fallback.
    expect(ActivityCopy.icon(_event('warehouse.updated')), Icons.edit_outlined);
  });

  test('an action with no verb at all falls back rather than crashing', () {
    expect(ActivityCopy.icon(_event('mystery')), Icons.circle_outlined);
  });

  test('the status separates a follow from a heart', () {
    expect(
      ActivityCopy.icon(_event('engagement.added', status: 'follow')),
      Icons.storefront_outlined,
    );
    expect(
      ActivityCopy.icon(_event('engagement.added', status: 'love')),
      Icons.favorite_outline,
    );
  });
}
