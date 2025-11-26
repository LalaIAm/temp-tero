CREATE OR REPLACE FUNCTION is_admin()
RETURNS BOOLEAN AS $$
BEGIN
  RETURN (
    SELECT COALESCE(
      (current_setting('request.jwt.claims', true)::json->>'role') = 'admin',
      false
    )
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP POLICY IF EXISTS "Users can view their own readings" ON readings;
CREATE POLICY "Users can view their own readings"
  ON readings FOR SELECT
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can insert their own readings" ON readings;
CREATE POLICY "Users can insert their own readings"
  ON readings FOR INSERT
  WITH CHECK (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can update their own readings" ON readings;
CREATE POLICY "Users can update their own readings"
  ON readings FOR UPDATE
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can delete their own readings" ON readings;
CREATE POLICY "Users can delete their own readings"
  ON readings FOR DELETE
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can view their own journal entries" ON journal_entries;
CREATE POLICY "Users can view their own journal entries"
  ON journal_entries FOR SELECT
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can insert their own journal entries" ON journal_entries;
CREATE POLICY "Users can insert their own journal entries"
  ON journal_entries FOR INSERT
  WITH CHECK (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can update their own journal entries" ON journal_entries;
CREATE POLICY "Users can update their own journal entries"
  ON journal_entries FOR UPDATE
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can delete their own journal entries" ON journal_entries;
CREATE POLICY "Users can delete their own journal entries"
  ON journal_entries FOR DELETE
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can view their own notification preferences" ON notification_preferences;
CREATE POLICY "Users can view their own notification preferences"
  ON notification_preferences FOR SELECT
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can insert their own notification preferences" ON notification_preferences;
CREATE POLICY "Users can insert their own notification preferences"
  ON notification_preferences FOR INSERT
  WITH CHECK (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can update their own notification preferences" ON notification_preferences;
CREATE POLICY "Users can update their own notification preferences"
  ON notification_preferences FOR UPDATE
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Users can delete their own notification preferences" ON notification_preferences;
CREATE POLICY "Users can delete their own notification preferences"
  ON notification_preferences FOR DELETE
  USING (auth.uid() = user_id OR is_admin());

DROP POLICY IF EXISTS "Published spreads are viewable by all authenticated users" ON spreads;
CREATE POLICY "Published spreads are viewable by all authenticated users"
  ON spreads FOR SELECT
  USING (is_published = true OR is_admin());

DROP POLICY IF EXISTS "Only admins can insert spreads" ON spreads;
CREATE POLICY "Only admins can insert spreads"
  ON spreads FOR INSERT
  WITH CHECK (is_admin());

DROP POLICY IF EXISTS "Only admins can update spreads" ON spreads;
CREATE POLICY "Only admins can update spreads"
  ON spreads FOR UPDATE
  USING (is_admin());

DROP POLICY IF EXISTS "Only admins can delete spreads" ON spreads;
CREATE POLICY "Only admins can delete spreads"
  ON spreads FOR DELETE
  USING (is_admin());

DROP POLICY IF EXISTS "Published cards are viewable by all authenticated users" ON cards;
CREATE POLICY "Published cards are viewable by all authenticated users"
  ON cards FOR SELECT
  USING (is_published = true OR is_admin());

DROP POLICY IF EXISTS "Only admins can insert cards" ON cards;
CREATE POLICY "Only admins can insert cards"
  ON cards FOR INSERT
  WITH CHECK (is_admin());

DROP POLICY IF EXISTS "Only admins can update cards" ON cards;
CREATE POLICY "Only admins can update cards"
  ON cards FOR UPDATE
  USING (is_admin());

DROP POLICY IF EXISTS "Only admins can delete cards" ON cards;
CREATE POLICY "Only admins can delete cards"
  ON cards FOR DELETE
  USING (is_admin());
