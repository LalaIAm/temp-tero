SET request.jwt.claims = '{"sub": "test-user-uuid", "role": "user"}';

SELECT 'Testing as normal user...' as test_phase;

SELECT 'Test 1: User can view own readings' as test_name;
SELECT COUNT(*) as should_work FROM readings WHERE user_id = 'test-user-uuid';

SELECT 'Test 2: User cannot view other readings' as test_name;
SELECT COUNT(*) as should_be_zero FROM readings WHERE user_id != 'test-user-uuid';

SELECT 'Test 3: User can view published spreads' as test_name;
SELECT COUNT(*) as should_work FROM spreads WHERE is_published = true;

SELECT 'Test 4: User cannot view unpublished spreads' as test_name;
SELECT COUNT(*) as should_be_zero FROM spreads WHERE is_published = false;

SELECT 'Test 5: User can view own journal entries' as test_name;
SELECT COUNT(*) as should_work FROM journal_entries WHERE user_id = 'test-user-uuid';

SELECT 'Test 6: User can view own notification preferences' as test_name;
SELECT COUNT(*) as should_work FROM notification_preferences WHERE user_id = 'test-user-uuid';

SET request.jwt.claims = '{"sub": "admin-user-uuid", "role": "admin"}';

SELECT 'Testing as admin user...' as test_phase;

SELECT 'Test 7: Admin can view all readings' as test_name;
SELECT COUNT(*) as should_work FROM readings;

SELECT 'Test 8: Admin can view all spreads' as test_name;
SELECT COUNT(*) as should_work FROM spreads;

SELECT 'Test 9: Admin can view all cards' as test_name;
SELECT COUNT(*) as should_work FROM cards;

SELECT 'Test 10: Admin can view all journal entries' as test_name;
SELECT COUNT(*) as should_work FROM journal_entries;

SELECT 'Test 11: Check is_admin() function' as test_name;
SELECT is_admin() as should_be_true;

SET request.jwt.claims = '{"sub": "test-user-uuid", "role": "user"}';

SELECT 'Test 12: Check is_admin() for normal user' as test_name;
SELECT is_admin() as should_be_false;

SELECT 'All validation tests complete!' as result;
