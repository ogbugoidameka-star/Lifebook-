// Paystack verification Edge Function starter. Configure PAYSTACK_SECRET_KEY as a Supabase secret.
// Before production, authenticate the user, verify reference ownership, expected amount/currency,
// prevent replay, and activate subscriptions only through trusted server-side database logic.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve(async (req) => {
 if(req.method!=="POST") return new Response("Method not allowed",{status:405});
 const {reference}=await req.json().catch(()=>({reference:null}));
 if(!reference||typeof reference!=="string") return Response.json({error:"reference required"},{status:400});
 const secret=Deno.env.get("PAYSTACK_SECRET_KEY");
 if(!secret) return Response.json({error:"Payment not configured"},{status:500});
 const r=await fetch(`https://api.paystack.co/transaction/verify/${encodeURIComponent(reference)}`,{headers:{Authorization:`Bearer ${secret}`}});
 const result=await r.json();
 if(!r.ok||!result.status||result.data?.status!=="success") return Response.json({verified:false},{status:400});
 // TODO: validate amount (Premium ₦2,500 = 250000 kobo; Ads ₦20,000 = 2000000 kobo), NGN,
 // logged-in user and pending plan; then update DB via service-role on server only.
 return Response.json({verified:true,reference:result.data.reference,amount:result.data.amount,currency:result.data.currency,activation:"not implemented"});
});
