# 1.3 staging checklist

Do not distribute the old offline builds. Previously downloaded copies still work locally.
Keep licensing outside the exposed API schemas. Use the SQL editor as project owner only.

1. Export personal data on both old installations. Verify pending changes are synced. The new client leaves daily_dashboard.sqlite untouched and starts a separate cache per account. Local-only items require reconciliation before switching.
2. Test migration 002 on a staging copy first. It immediately blocks old clients from cloud data. Enable email confirmation and configure delivery. Use a verified owner UUID from Authentication → Users before switching devices.
3. After confirming payment and matching the verified buyer, use the following SQL with their actual UUID. New customers must have attempted sign-in once.

```sql
update licensing.accounts set status='active', activated_at=now()
where user_id='CUSTOMER_UUID' returning user_id,status;
```

Expect one row. To suspend, set status to 'suspended'. To restore, set it to 'active'. For replacement devices, have the customer sign out online first. For a lost device revoke the old auth session before freeing its slot. Simply deleting a slot lets a valid session reclaim it.

4. Test pending, approved, expired and suspended users, direct database access, simultaneous same-platform registrations, logout and account switching. Confirm the two users see separate records and settings. Verify both devices before production cutover.

This preview requires connectivity. Slots track sessions with client-reported platform, not physical hardware. Browser access is denied. Password recovery, offline licenses, notification cleanup on logout and production signing remain release blockers.
