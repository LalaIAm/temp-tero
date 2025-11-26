import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders, status: 200 });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const supabaseServiceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const supabase = createClient(supabaseUrl, supabaseServiceKey);

    const { email, provider, userId } = await req.json();

    const { data: existingUsers, error: searchError } = await supabase.auth.admin.listUsers();
    
    if (searchError) {
      throw searchError;
    }

    const existingUser = existingUsers.users.find(
      (user) => user.email === email && user.id !== userId
    );

    if (existingUser) {
      const { error: linkError } = await supabase.auth.admin.updateUserById(
        existingUser.id,
        {
          app_metadata: {
            providers: [...(existingUser.app_metadata?.providers || []), provider]
          }
        }
      );

      if (linkError) {
        throw linkError;
      }

      return new Response(
        JSON.stringify({ 
          success: true, 
          message: 'Account linked successfully',
          linkedUserId: existingUser.id 
        }),
        { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
      );
    }

    return new Response(
      JSON.stringify({ 
        success: true, 
        message: 'No existing account found to link' 
      }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 }
    );

  } catch (error) {
    return new Response(
      JSON.stringify({ error: error.message }),
      { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 400 }
    );
  }
});
