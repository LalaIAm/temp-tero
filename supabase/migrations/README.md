# Supabase Migrations - Authentication & Access Control

This directory contains SQL migrations for implementing Row Level Security (RLS) and authentication for the Webdoodle tarot application.

## Admin Role Configuration

### JWT Claim Structure
The RLS policies use a JWT claim to identify admin users:

**Claim Name:** `role`  
**Expected Value:** `admin`

Example JWT payload:
```json
{
  "sub": "user-uuid",
  "email": "admin@example.com",
  "role": "admin"
}
```

### Setting Admin Role
To grant admin access to a user, update their JWT claims in Supabase:

1. Go to Authentication > Users in Supabase Dashboard
2. Select the user
3. Update their `raw_user_meta_data` or use the Admin API:

```sql
UPDATE auth.users 
SET raw_app_meta_data = jsonb_set(
  COALESCE(raw_app_meta_data, '{}'::jsonb),
  '{role}',
  '"admin"'
)
WHERE email = 'admin@example.com';
```

## Migration Files

### 20240101_initial_schema.sql
Creates the core database schema:
- `spreads` - Tarot spread layouts (admin-managed)
- `cards` - Tarot card definitions (admin-managed)
- `readings` - User tarot readings (user-scoped)
- `journal_entries` - User journal entries linked to readings (user-scoped)
- `notification_preferences` - User notification settings (user-scoped)

**Key Features:**
- Foreign key constraints with appropriate cascade behavior
- `journal_entries` cascade delete when `readings` are deleted
- Indexes on frequently queried columns
- RLS enabled on all tables

### 20240102_rls_policies.sql
Implements Row Level Security policies:

**User-Scoped Tables** (readings, journal_entries, notification_preferences):
- Users can only SELECT/INSERT/UPDATE/DELETE their own records
- Admins can access all records

**Admin-Only Tables** (spreads, cards):
- Published items are viewable by all authenticated users
- Only admins can INSERT/UPDATE/DELETE

**Helper Function:**
- `is_admin()` - Checks if current user has admin role in JWT

## Testing RLS Policies

### Local Testing with SQL

#### Test as Normal User
```sql
SET request.jwt.claims = '{"sub": "user-uuid-123", "role": "user"}';

SELECT * FROM readings WHERE user_id = 'user-uuid-123';

SELECT * FROM readings WHERE user_id = 'different-user-uuid';

INSERT INTO readings (user_id, question, cards_drawn) 
VALUES ('user-uuid-123', 'Test question', '[]'::jsonb);
```

**Expected Results:**
- ✅ Can view own readings
- ❌ Cannot view other users' readings
- ✅ Can insert own readings

#### Test as Admin
```sql
SET request.jwt.claims = '{"sub": "admin-uuid", "role": "admin"}';

SELECT * FROM readings;

SELECT * FROM spreads;

INSERT INTO spreads (name, description, positions) 
VALUES ('Test Spread', 'Description', '[]'::jsonb);

UPDATE cards SET is_published = true WHERE id = 'card-uuid';
```

**Expected Results:**
- ✅ Can view all readings
- ✅ Can view all spreads
- ✅ Can insert/update spreads and cards

#### Test Published Content Access
```sql
SET request.jwt.claims = '{"sub": "user-uuid-123", "role": "user"}';

SELECT * FROM spreads WHERE is_published = true;

SELECT * FROM cards WHERE is_published = true;
```

**Expected Results:**
- ✅ Can view published spreads
- ✅ Can view published cards
- ❌ Cannot view unpublished content

### Testing in Supabase Dashboard

1. Go to SQL Editor in Supabase Dashboard
2. Use the test queries above
3. Verify policies work as expected

### Testing with Supabase Client

```typescript
// As authenticated user
const { data: myReadings } = await supabase
  .from('readings')
  .select('*');

// Should only return current user's readings

// As admin
const { data: allReadings } = await supabase
  .from('readings')
  .select('*');

// Should return all readings
```

## Account Linking Strategy

### Edge Function: link-oauth-account

**Purpose:** Automatically link Google OAuth accounts to existing email/password accounts when the email matches.

**Location:** `supabase/functions/link-oauth-account/index.ts`

**How It Works:**
1. Triggered when a user signs in with Google OAuth
2. Checks if an existing account with the same email exists
3. If found, links the Google provider to the existing account
4. If not found, allows normal account creation

**Deployment:**
```bash
supabase functions deploy link-oauth-account
```

**Webhook Configuration:**
Set up a webhook in Supabase Dashboard (Authentication > Hooks):
- Event: `auth.user.created` or `auth.user.signed_in`
- Endpoint: Your deployed function URL
- Payload: Include `email`, `provider`, and `userId`

**Manual Invocation:**
```typescript
const { data, error } = await supabase.functions.invoke('link-oauth-account', {
  body: {
    email: 'user@example.com',
    provider: 'google',
    userId: 'new-user-uuid'
  }
});
```

**Rollback Strategy:**
If linking fails:
1. The new OAuth account remains separate
2. User can manually merge accounts through support
3. No data loss occurs - both accounts remain intact

## Running Migrations

### Using Supabase CLI
```bash
supabase db push
```

### Manual Execution
1. Go to SQL Editor in Supabase Dashboard
2. Copy and paste migration file contents
3. Execute in order (20240101, then 20240102)

## Validation Checklist

- [ ] All tables have RLS enabled
- [ ] Users can only access their own readings/journal entries/preferences
- [ ] Admins can access all user data
- [ ] Published spreads/cards are viewable by authenticated users
- [ ] Only admins can manage spreads/cards
- [ ] `journal_entries` cascade delete with `readings`
- [ ] Admin JWT claim is properly configured
- [ ] Account linking function is deployed (if using OAuth)

## Security Notes

- RLS is enforced at the database level - client-side checks are not relied upon
- Minimum privilege principle applied - no broad public grants
- Admin access requires explicit JWT claim
- All policies use `SECURITY DEFINER` functions where needed
- Foreign key constraints prevent orphaned records

## Troubleshooting

### Policy Not Working
1. Verify RLS is enabled: `SELECT tablename, rowsecurity FROM pg_tables WHERE schemaname = 'public';`
2. Check JWT claims: `SELECT current_setting('request.jwt.claims', true);`
3. Verify policy exists: `SELECT * FROM pg_policies WHERE tablename = 'your_table';`

### Admin Access Denied
1. Verify JWT contains `"role": "admin"`
2. Check `is_admin()` function returns true
3. Ensure user's `raw_app_meta_data` has role set

### Account Linking Not Working
1. Check Edge Function logs in Supabase Dashboard
2. Verify webhook is configured correctly
3. Test function manually with sample payload
