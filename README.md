## Offline Support

The app supports offline mode with the following features:

### How to Test Offline Mode:
1. Go to Profile/Settings screen
2. Toggle "Offline Mode" switch
3. App will show "OFFLINE MODE" banner at top
4. Data will be loaded from cache
5. Any changes made offline are queued for sync

### Pending Operations:
- When offline, create/update/delete operations are queued
- When back online, click "Sync" to sync pending operations
- View pending operations in Profile screen

### Simulated Errors:
To trigger simulated errors:
1. **404 Error**: Try to access a non-existent task ID
2. **Network Timeout**: App simulates timeout after 5 seconds
3. **Validation Error**: Enter invalid data in forms

## Notifications (Bonus)

The app includes a notifications system:
- Unread notifications show with a badge
- Mark individual or all notifications as read
- Tap notification to navigate to the task

## Testing

### Run Tests:
```bash
flutter test