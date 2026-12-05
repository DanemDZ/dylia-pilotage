// GET /api/sante : vérifie que l'API et la base D1 répondent.
export async function onRequestGet({ env }) {
  try {
    const ligne = await env.DB.prepare('SELECT COUNT(*) AS n FROM familles').first();
    return Response.json({
      ok: true,
      familles: ligne.n,
      heure: new Date().toISOString(),
    });
  } catch (erreur) {
    return Response.json(
      { ok: false, erreur: 'Base de données indisponible ou migrations non appliquées' },
      { status: 500 }
    );
  }
}
