-- Ownership + verification gate for wallet RPCs.
-- add_test_funds and deduct_wallet_balance were executable by any authenticated
-- user against any wallet id. Both now require: caller is the wallet owner AND
-- the caller's creator account is verification-approved (or super admin).
-- Signatures and return shapes unchanged.

CREATE OR REPLACE FUNCTION add_test_funds(p_wallet_id uuid, p_amount numeric)
RETURNS creator_wallets
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  result creator_wallets;
  wallet_creator_id uuid;
BEGIN
  SELECT creator_id INTO wallet_creator_id
  FROM creator_wallets WHERE id = p_wallet_id;

  IF wallet_creator_id IS NULL OR wallet_creator_id <> auth.uid() THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM creators
    WHERE id = auth.uid()
      AND (verification_status = 'approved' OR is_super_admin = true)
  ) THEN
    RAISE EXCEPTION 'Unauthorized';
  END IF;

  UPDATE creator_wallets
  SET available_balance = available_balance + p_amount,
      updated_at = now()
  WHERE id = p_wallet_id
  RETURNING * INTO result;

  INSERT INTO creator_transactions (wallet_id, creator_id, type, description, amount, status)
  SELECT p_wallet_id, creator_id, 'credit', 'Test funds added', p_amount, 'completed'
  FROM creator_wallets WHERE id = p_wallet_id;

  RETURN result;
END;
$$;

CREATE OR REPLACE FUNCTION deduct_wallet_balance(
  p_wallet_id uuid,
  p_amount numeric,
  p_description text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  current_balance numeric;
  wallet_creator_id uuid;
BEGIN
  SELECT available_balance, creator_id INTO current_balance, wallet_creator_id
  FROM creator_wallets WHERE id = p_wallet_id FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('success', false, 'error', 'Wallet not found');
  END IF;

  IF wallet_creator_id <> auth.uid() THEN
    RETURN jsonb_build_object('success', false, 'error', 'Unauthorized');
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM creators
    WHERE id = auth.uid()
      AND (verification_status = 'approved' OR is_super_admin = true)
  ) THEN
    RETURN jsonb_build_object('success', false, 'error', 'Unauthorized');
  END IF;

  IF current_balance < p_amount THEN
    RETURN jsonb_build_object('success', false, 'error', 'Insufficient balance', 'new_balance', current_balance);
  END IF;

  UPDATE creator_wallets
  SET available_balance = available_balance - p_amount,
      updated_at = now()
  WHERE id = p_wallet_id;

  INSERT INTO creator_transactions (wallet_id, creator_id, type, description, amount, status)
  VALUES (p_wallet_id, wallet_creator_id, 'debit', p_description, p_amount, 'completed');

  RETURN jsonb_build_object('success', true, 'new_balance', current_balance - p_amount);
END;
$$;

REVOKE EXECUTE ON FUNCTION add_test_funds(uuid, numeric) FROM PUBLIC, anon;
REVOKE EXECUTE ON FUNCTION deduct_wallet_balance(uuid, numeric, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION add_test_funds(uuid, numeric) TO authenticated;
GRANT EXECUTE ON FUNCTION deduct_wallet_balance(uuid, numeric, text) TO authenticated;