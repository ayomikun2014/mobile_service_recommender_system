// Supabase Edge Function to send FCM Push Notifications via Firebase HTTP v1 API
// Deploy with: supabase functions deploy push-notification
import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

interface Payload {
  type: string;
  record: any;
  old_record?: any;
}

serve(async (req) => {
  try {
    const payload: Payload = await req.json();
    console.log("Database webhook payload received:", payload);

    const { record, old_record, type } = payload;
    let targetUserId = "";
    let title = "ArtisanLink Update";
    let body = "";

    if (type === "UPDATE" && record.status !== old_record?.status) {
      targetUserId = record.client_id || record.clientId;
      title = "Booking Update";
      body = `Your booking status has changed to "${record.status}".`;
    } else if (type === "INSERT" && record.title) {
      // Announcement or notification
      targetUserId = record.user_id || record.userId;
      title = record.title;
      body = record.body || "";
    }

    if (!targetUserId) {
      return new Response(JSON.stringify({ message: "No target user ID" }), {
        headers: { "Content-Type": "application/json" },
        status: 200,
      });
    }

    // Query target user's FCM token from Supabase DB
    const supabaseUrl = Deno.env.get("SUPABASE_URL") ?? "";
    const supabaseServiceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ?? "";

    const userRes = await fetch(
      `${supabaseUrl}/rest/v1/profiles?id=eq.${targetUserId}&select=fcm_token`,
      {
        headers: {
          apikey: supabaseServiceKey,
          Authorization: `Bearer ${supabaseServiceKey}`,
        },
      }
    );

    const users = await userRes.json();
    const fcmToken = users[0]?.fcm_token;

    if (!fcmToken) {
      return new Response(
        JSON.stringify({ message: "User has no FCM token saved" }),
        { headers: { "Content-Type": "application/json" }, status: 200 }
      );
    }

    console.log(`Sending FCM push notification to token ${fcmToken}...`);
    // Note: Provide FCM_SERVER_KEY or Google OAuth Token in Supabase Secrets
    const fcmServerKey = Deno.env.get("FCM_SERVER_KEY");

    if (fcmServerKey) {
      const fcmRes = await fetch("https://fcm.googleapis.com/fcm/send", {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `key=${fcmServerKey}`,
        },
        body: JSON.stringify({
          to: fcmToken,
          notification: { title, body },
          data: { recordId: record.id },
        }),
      });

      const fcmResult = await fcmRes.json();
      console.log("FCM Result:", fcmResult);
    }

    return new Response(
      JSON.stringify({ success: true, targetUserId, title, body }),
      { headers: { "Content-Type": "application/json" }, status: 200 }
    );
  } catch (err: any) {
    console.error("Error sending push notification:", err);
    return new Response(JSON.stringify({ error: err.message }), {
      headers: { "Content-Type": "application/json" },
      status: 500,
    });
  }
});
