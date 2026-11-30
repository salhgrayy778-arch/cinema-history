import { createClient } from "https://esm.sh/@supabase/supabase-js@2.49.1";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};

const json = (body: unknown, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, "Content-Type": "application/json; charset=utf-8" },
  });

const normalise = (value: string) =>
  value.normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    .toLowerCase().replace(/&/g, " and ").replace(/[^\p{L}\p{N}]+/gu, " ")
    .trim().replace(/\s+/g, " ");

function titleVariants(value: string) {
  const variants = new Set<string>();
  const full = value.trim();
  if (full) variants.add(full);
  const match = full.match(/\(([^()]{2,})\)/);
  if (match?.[1]) variants.add(match[1].trim());
  const before = full.split("(")[0].trim();
  if (before && before !== full) variants.add(before);
  return [...variants].filter(Boolean);
}

function similarity(a: string, b: string) {
  const x = normalise(a), y = normalise(b);
  if (!x || !y) return 0;
  if (x === y) return 1;
  const grams = (s: string) => {
    const out = new Map<string, number>();
    const padded = " " + s + " ";
    for (let i = 0; i < padded.length - 1; i++) {
      const g = padded.slice(i, i + 2);
      out.set(g, (out.get(g) || 0) + 1);
    }
    return out;
  };
  const gx = grams(x), gy = grams(y);
  let overlap = 0;
  for (const [gram, count] of gx) overlap += Math.min(count, gy.get(gram) || 0);
  const total = [...gx.values()].reduce((a, b) => a + b, 0) +
    [...gy.values()].reduce((a, b) => a + b, 0);
  return total ? (2 * overlap) / total : 0;
}

async function tmdbFetch(path: string, apiKey: string) {
  const separator = path.includes("?") ? "&" : "?";
  const url = `https://api.themoviedb.org/3${path}${separator}api_key=${encodeURIComponent(apiKey)}`;
  const response = await fetch(url, { headers: { accept: "application/json" } });
  if (!response.ok) {
    const detail = await response.text();
    throw new Error(`TMDB ${response.status}: ${detail.slice(0, 240)}`);
  }
  return await response.json();
}

async function searchMovie(query: string, year: number | null, apiKey: string, language = "en-US") {
  const params = new URLSearchParams({ query, include_adult: "false", language, page: "1" });
  if (year) params.set("year", String(year));
  const result = await tmdbFetch(`/search/movie?${params.toString()}`, apiKey);
  return Array.isArray(result.results) ? result.results : [];
}

async function searchTv(query: string, year: number | null, apiKey: string, language = "en-US") {
  const params = new URLSearchParams({ query, include_adult: "false", language, page: "1" });
  if (year) params.set("first_air_date_year", String(year));
  const result = await tmdbFetch(`/search/tv?${params.toString()}`, apiKey);
  return Array.isArray(result.results) ? result.results : [];
}

function candidateSummary(item: any, mediaType = item.media_type || "movie") {
  const isTv = mediaType === "tv";
  return {
    id: item.id,
    media_type: isTv ? "tv" : "movie",
    title: item.title || item.name || "",
    original_title: item.original_title || item.original_name || "",
    release_date: item.release_date || item.first_air_date || null,
    poster_path: item.poster_path || null,
    vote_average: item.vote_average ?? null,
    vote_count: item.vote_count ?? null,
    overview: item.overview || "",
    original_language: item.original_language || null,
  };
}

async function getDetails(tmdbId: number, mediaType: string, apiKey: string) {
  const namespace = mediaType === "tv" ? "tv" : "movie";
  return await tmdbFetch(`/${namespace}/${tmdbId}?language=en-US&append_to_response=credits,external_ids`, apiKey);
}

function metadataFrom(details: any, mediaType: string) {
  const isTv = mediaType === "tv";
  const crew = Array.isArray(details.credits?.crew) ? details.credits.crew : [];
  const directors = crew.filter((person: any) => person.job === "Director").map((p: any) => p.name);
  const creators = (Array.isArray(details.created_by) ? details.created_by : [])
    .map((person: any) => person.name).filter(Boolean);
  const cast = (Array.isArray(details.credits?.cast) ? details.credits.cast : [])
    .slice(0, 10).map((p: any) => ({ name: p.name, character: p.character || "", profile_path: p.profile_path || null }));
  const countries = (details.production_countries || []).map((c: any) => ({ iso_3166_1: c.iso_3166_1, name: c.name }));
  const genres = (details.genres || []).map((g: any) => ({ id: g.id, name: g.name }));
  const networks = isTv ? (details.networks || []).map((n: any) => ({
    id: n.id, name: n.name, logo_path: n.logo_path || null, origin_country: n.origin_country || null,
  })) : [];
  const releaseDate = isTv ? (details.first_air_date || null) : (details.release_date || null);
  const episodeRuntime = isTv && Array.isArray(details.episode_run_time)
    ? (details.episode_run_time.find((value: any) => Number(value) > 0) || null)
    : null;
  return {
    tmdb_id: details.id,
    tmdb_media_type: isTv ? "tv" : "movie",
    tmdb_title: details.title || details.name || null,
    tmdb_original_title: details.original_title || details.original_name || null,
    tmdb_release_date: releaseDate,
    tmdb_first_air_date: isTv ? (details.first_air_date || null) : null,
    tmdb_last_air_date: isTv ? (details.last_air_date || null) : null,
    tmdb_season_count: isTv ? (details.number_of_seasons ?? null) : null,
    tmdb_episode_count: isTv ? (details.number_of_episodes ?? null) : null,
    tmdb_episode_runtime_minutes: episodeRuntime,
    tmdb_created_by: isTv ? (creators.join("، ") || null) : null,
    tmdb_networks: networks,
    tmdb_tv_status: isTv ? (details.status || null) : null,
    tmdb_poster_path: details.poster_path || null,
    tmdb_backdrop_path: details.backdrop_path || null,
    tmdb_overview: details.overview || null,
    tmdb_tagline: details.tagline || null,
    tmdb_runtime_minutes: isTv ? null : (details.runtime || null),
    tmdb_vote_average: details.vote_average ?? null,
    tmdb_vote_count: details.vote_count ?? null,
    tmdb_director: isTv ? null : (directors.join("، ") || null),
    tmdb_genres: genres,
    tmdb_original_language: details.original_language || null,
    tmdb_production_countries: countries,
    tmdb_cast: cast,
    tmdb_imdb_id: details.external_ids?.imdb_id || null,
    tmdb_homepage: details.homepage || null,
    tmdb_url: `https://www.themoviedb.org/${isTv ? "tv" : "movie"}/${details.id}`,
    tmdb_match_status: "matched",
    tmdb_candidates: [],
    tmdb_last_error: null,
    tmdb_checked_at: new Date().toISOString(),
  };
}

async function saveDetails(db: any, filmId: number, tmdbId: number, mediaType: string, apiKey: string, confidence: number | null) {
  if (mediaType !== "movie" && mediaType !== "tv") throw new Error("media_type must be movie or tv.");
  const details = await getDetails(tmdbId, mediaType, apiKey);
  const row = { ...metadataFrom(details, mediaType), tmdb_match_confidence: safeConfidence(confidence) };
  const { data, error } = await db.from("films").update(row).eq("id", filmId)
    .select("id,title_original,title_fa,tmdb_id,tmdb_media_type,tmdb_title,tmdb_release_date,tmdb_poster_path,tmdb_director,tmdb_created_by,tmdb_season_count,tmdb_episode_count,tmdb_vote_average,tmdb_url,tmdb_match_status").single();
  if (error) throw error;
  return data;
}

async function getFilm(db: any, filmId: number) {
  const { data, error } = await db.from("films")
    .select("id,title_original,title_fa,release_year,tmdb_media_type,tmdb_match_status")
    .eq("id", filmId).single();
  if (error) throw error;
  return data;
}

async function searchForFilm(film: any, apiKey: string) {
  const variants = titleVariants(film.title_original || film.title_fa || "");
  if (film.title_fa && !variants.includes(film.title_fa)) variants.push(film.title_fa);
  const all = new Map<string, any>();
  for (const query of variants.slice(0, 3)) {
    const language = /[\u0600-\u06FF]/.test(query) ? "fa-IR" : "en-US";
    let [movies, shows] = await Promise.all([
      searchMovie(query, film.release_year || null, apiKey, language),
      searchTv(query, film.release_year || null, apiKey, language),
    ]);
    if (film.release_year) {
      [movies, shows] = await Promise.all([
        movies.length ? Promise.resolve(movies) : searchMovie(query, null, apiKey, language),
        shows.length ? Promise.resolve(shows) : searchTv(query, null, apiKey, language),
      ]);
    }
    for (const item of movies) if (item?.id) all.set(`movie:${item.id}`, candidateSummary(item, "movie"));
    for (const item of shows) if (item?.id) all.set(`tv:${item.id}`, candidateSummary(item, "tv"));
    if (all.size >= 16) break;
  }
  return [...all.values()];
}

async function searchUnscopedForFilm(film: any, apiKey: string) {
  const variants = titleVariants(film.title_original || film.title_fa || "");
  if (film.title_fa && !variants.includes(film.title_fa)) variants.push(film.title_fa);
  const all = new Map<string, any>();
  for (const query of variants.slice(0, 4)) {
    const language = /[\u0600-\u06FF]/.test(query) ? "fa-IR" : "en-US";
    const [movies, shows] = await Promise.all([
      searchMovie(query, null, apiKey, language),
      searchTv(query, null, apiKey, language),
    ]);
    for (const item of movies) if (item?.id) all.set(`movie:${item.id}`, candidateSummary(item, "movie"));
    for (const item of shows) if (item?.id) all.set(`tv:${item.id}`, candidateSummary(item, "tv"));
    if (all.size >= 40) break;
  }
  return [...all.values()];
}

function rankCandidates(film: any, results: any[]) {
  const variants = titleVariants(film.title_original || "");
  if (film.title_fa) variants.push(film.title_fa);
  const ranked = results.map((movie) => {
    const titleFields = [movie.title || "", movie.original_title || ""];
    const titleScore = Math.max(0, ...variants.flatMap((v) =>
      titleFields.map((t) => similarity(v, t))
    ));
    const candidateYear = Number(String(movie.release_date || "").slice(0, 4)) || null;
    const sourceYear = Number(film.release_year) || null;
    const exact = variants.some((v) => titleFields.some((t) => normalise(v) === normalise(t)));
    let yearScore = 0;
    if (sourceYear && candidateYear) yearScore = sourceYear === candidateYear ? 1 : (Math.abs(sourceYear - candidateYear) === 1 ? 0.25 : -1);
    const score = sourceYear ? titleScore * 0.82 + yearScore * 0.18 : titleScore;
    return { movie, titleScore, candidateYear, exact, score };
  }).sort((a, b) => b.score - a.score);
  const exactTop = ranked.filter((x) => x.exact && (!film.release_year || x.candidateYear === Number(film.release_year)));
  const top = exactTop.length === 1 ? exactTop[0] : ranked[0];
  const second = ranked.find((x) => x !== top);
  const ambiguous = !film.release_year && exactTop.length > 1;
  const confident = !!top && top.exact && top.titleScore >= 0.98 &&
    (!film.release_year || top.candidateYear === Number(film.release_year)) &&
    !ambiguous && (!second || top.score - second.score >= 0.08 || exactTop.length === 1);
  return { ranked, top, confident };
}

function safeConfidence(value: number | null) {
  if (value === null || value === undefined || !Number.isFinite(Number(value))) return null;
  return Math.min(1, Math.max(0, Number(value)));
}

async function persistCandidates(db: any, filmId: number, ranked: any[], status: string, confidence: number | null, errorText: string | null = null) {
  const candidates = ranked.slice(0, 6).map((x) => candidateSummary(x.movie));
  const { error } = await db.from("films").update({
    tmdb_candidates: candidates,
    tmdb_match_status: status,
    tmdb_match_confidence: safeConfidence(confidence),
    tmdb_checked_at: new Date().toISOString(),
    tmdb_last_error: errorText,
  }).eq("id", filmId);
  if (error) throw error;
  return candidates;
}

Deno.serve(async (req: Request) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: corsHeaders });
  if (req.method !== "POST") return json({ error: "Method not allowed" }, 405);

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL") || "";
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY") || "";
    const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY") ||
      (() => {
        try { return JSON.parse(Deno.env.get("SUPABASE_SECRET_KEYS") || "{}").service_role || ""; }
        catch { return ""; }
      })();
    if (!supabaseUrl || !anonKey || !serviceKey) return json({ error: "Supabase function environment is incomplete." }, 500);

    const db = createClient(supabaseUrl, serviceKey, {
      auth: { persistSession: false, autoRefreshToken: false },
    });
    const body = await req.json();
    const action = String(body.action || "");
    const runnerHeader = req.headers.get("x-cinema-runner") || "";
    let internalRunner = false;
    if (["enrich_batch", "retry_batch", "apply_match", "auto_exact_batch", "deep_search_batch", "search", "tv_scan_batch"].includes(action) && runnerHeader) {
      const { data: runnerKey, error: runnerError } = await db.rpc("get_tmdb_catalog_runner_key");
      internalRunner = !runnerError && !!runnerKey && runnerHeader === runnerKey;
    }
    if (!internalRunner) {
      const authorization = req.headers.get("Authorization") || "";
      if (!authorization.startsWith("Bearer ")) return json({ error: "Authentication required." }, 401);
      const authClient = createClient(supabaseUrl, anonKey, {
        global: { headers: { Authorization: authorization } },
        auth: { persistSession: false, autoRefreshToken: false },
      });
      const { data: userResult, error: authError } = await authClient.auth.getUser();
      if (authError || !userResult.user) return json({ error: "Invalid session." }, 401);
    }

    const { data: apiKey, error: keyError } = await db.rpc("get_tmdb_api_key");
    if (keyError || !apiKey) return json({ error: "TMDB API key is not configured in Supabase Vault." }, 500);
    if (action === "search") {
      const filmId = Number(body.film_id);
      if (!Number.isInteger(filmId) || filmId <= 0) return json({ error: "film_id is required." }, 400);
      const film = await getFilm(db, filmId);
      const searchFilm = { ...film, title_original: body.query || film.title_original };
      const results = await searchForFilm(searchFilm, apiKey);
      const { ranked, top } = rankCandidates(searchFilm, results);
      const candidates = await persistCandidates(db, filmId, ranked, results.length ? "needs_review" : "not_found", top?.score ?? null);
      return json({ candidates });
    }

    if (action === "apply_match") {
      const filmId = Number(body.film_id), tmdbId = Number(body.tmdb_id);
      const mediaType = String(body.media_type || "movie");
      if (!Number.isInteger(filmId) || filmId <= 0 || !Number.isInteger(tmdbId) || tmdbId <= 0) {
        return json({ error: "film_id and tmdb_id are required." }, 400);
      }
      if (mediaType !== "movie" && mediaType !== "tv") return json({ error: "media_type must be movie or tv." }, 400);
      const result = await saveDetails(db, filmId, tmdbId, mediaType, apiKey, null);
      return json({ film: result });
    }

    if (action === "tv_scan_batch") {
      const batchSize = Math.min(Math.max(Number(body.batch_size) || 25, 1), 40);
      const { data: films, error: filmsError } = await db.from("films")
        .select("id,title_original,title_fa,release_year,tmdb_candidates")
        .eq("tmdb_match_status", "needs_review")
        .is("tmdb_media_type", null)
        .is("tmdb_tv_scanned_at", null)
        .order("id", { ascending: true })
        .limit(batchSize);
      if (filmsError) throw filmsError;

      let matched = 0, updatedCandidates = 0, noTvResult = 0, failed = 0;
      for (const film of (films || [])) {
        try {
          const variants = titleVariants(film.title_original || film.title_fa || "");
          if (film.title_fa && !variants.includes(film.title_fa)) variants.push(film.title_fa);
          const tvResults = new Map<number, any>();
          for (const query of variants.slice(0, 2)) {
            const language = /[\u0600-\u06FF]/.test(query) ? "fa-IR" : "en-US";
            let results = await searchTv(query, film.release_year || null, apiKey, language);
            if (!results.length && film.release_year) {
              results = await searchTv(query, null, apiKey, language);
            }
            for (const item of results) if (item?.id) tvResults.set(Number(item.id), candidateSummary(item, "tv"));
            if (tvResults.size >= 20) break;
          }
          if (!tvResults.size) {
            const { error: scanError } = await db.from("films")
              .update({ tmdb_tv_scanned_at: new Date().toISOString() })
              .eq("id", film.id);
            if (scanError) throw scanError;
            noTvResult++;
            continue;
          }

          const combined = new Map<string, any>();
          const oldCandidates = Array.isArray(film.tmdb_candidates) ? film.tmdb_candidates : [];
          for (const candidate of oldCandidates) {
            const mediaType = candidate.media_type === "tv" ? "tv" : "movie";
            const summary = candidateSummary(candidate, mediaType);
            if (summary.id) combined.set(`${mediaType}:${summary.id}`, summary);
          }
          for (const candidate of tvResults.values()) {
            combined.set(`tv:${candidate.id}`, candidate);
          }

          const { ranked, top, confident } = rankCandidates(film, [...combined.values()]);
          if (confident && top) {
            await saveDetails(db, film.id, Number(top.movie.id), top.movie.media_type || "movie", apiKey, Number(top.score.toFixed(3)));
            matched++;
          } else {
            await persistCandidates(db, film.id, ranked, "needs_review", top?.score ?? null);
            updatedCandidates++;
          }
          const { error: scanError } = await db.from("films")
            .update({ tmdb_tv_scanned_at: new Date().toISOString() })
            .eq("id", film.id);
          if (scanError) throw scanError;
        } catch (error) {
          failed++;
          await db.from("films").update({
            tmdb_last_error: String(error?.message || error).slice(0, 500),
            tmdb_checked_at: new Date().toISOString(),
          }).eq("id", film.id);
        }
      }
      const { count, error: countError } = await db.from("films")
        .select("id", { count: "exact", head: true })
        .eq("tmdb_match_status", "needs_review")
        .is("tmdb_media_type", null)
        .is("tmdb_tv_scanned_at", null);
      if (countError) throw countError;
      return json({
        processed: (films || []).length,
        matched,
        updated_candidates: updatedCandidates,
        no_tv_result: noTvResult,
        failed,
        remaining: count || 0,
      });
    }

    if (action === "deep_search_batch") {
      const batchSize = Math.min(Math.max(Number(body.batch_size) || 50, 1), 100);
      const { data: films, error: filmsError } = await db.from("films")
        .select("id,title_original,title_fa,release_year")
        .eq("tmdb_match_status", "not_found")
        .order("id", { ascending: true })
        .limit(batchSize);
      if (filmsError) throw filmsError;

      let matched = 0, needsReview = 0, notFound = 0, failed = 0;
      for (const film of (films || [])) {
        try {
          const results = await searchUnscopedForFilm(film, apiKey);
          if (!results.length) {
            await persistCandidates(db, film.id, [], "not_found", null);
            notFound++;
            continue;
          }
          const { ranked, top, confident } = rankCandidates(film, results);
          if (confident && top) {
            await saveDetails(db, film.id, Number(top.movie.id), top.movie.media_type || "movie", apiKey, Number(top.score.toFixed(3)));
            matched++;
          } else {
            await persistCandidates(db, film.id, ranked, "needs_review", top ? Number(top.score.toFixed(3)) : null);
            needsReview++;
          }
        } catch (error) {
          failed++;
          await db.from("films").update({
            tmdb_last_error: String(error?.message || error).slice(0, 500),
            tmdb_checked_at: new Date().toISOString(),
          }).eq("id", film.id);
        }
      }
      const { count, error: countError } = await db.from("films")
        .select("id", { count: "exact", head: true })
        .eq("tmdb_match_status", "not_found");
      if (countError) throw countError;
      return json({ processed: (films || []).length, matched, needs_review: needsReview, not_found: notFound, failed, remaining: count || 0 });
    }

    if (action === "auto_exact_batch") {
      const batchSize = Math.min(Math.max(Number(body.batch_size) || 400, 1), 500);
      const { data: films, error: filmsError } = await db.from("films")
        .select("id,title_original,title_fa,release_year,tmdb_candidates")
        .eq("tmdb_match_status", "needs_review")
        .not("release_year", "is", null)
        .order("id", { ascending: true })
        .limit(batchSize);
      if (filmsError) throw filmsError;

      let matched = 0, ambiguous = 0, skipped = 0, failed = 0;
      for (const film of (films || [])) {
        const variants = titleVariants(film.title_original || "");
        if (film.title_fa && !variants.includes(film.title_fa)) variants.push(film.title_fa);
        const candidates = Array.isArray(film.tmdb_candidates) ? film.tmdb_candidates : [];
        const exact = candidates.filter((movie: any) => {
          const candidateYear = Number(String(movie.release_date || "").slice(0, 4)) || null;
          if (!candidateYear || candidateYear !== Number(film.release_year)) return false;
          const fields = [movie.title || "", movie.original_title || ""];
          return variants.some((variant) => fields.some((field) => normalise(variant) === normalise(field)));
        });
        const unique = new Map<string, any>();
        for (const candidate of exact) {
          const id = Number(candidate.id);
          const mediaType = candidate.media_type === "tv" ? "tv" : "movie";
          if (Number.isInteger(id) && id > 0) unique.set(`${mediaType}:${id}`, { ...candidate, media_type: mediaType });
        }
        if (unique.size !== 1) {
          if (unique.size > 1) ambiguous++;
          else skipped++;
          continue;
        }
        const selected = [...unique.values()][0];
        try {
          await saveDetails(db, film.id, Number(selected.id), selected.media_type, apiKey, 1);
          matched++;
        } catch (error) {
          failed++;
          await db.from("films").update({
            tmdb_last_error: String(error?.message || error).slice(0, 500),
            tmdb_checked_at: new Date().toISOString(),
          }).eq("id", film.id);
        }
      }
      const { count, error: countError } = await db.from("films")
        .select("id", { count: "exact", head: true })
        .eq("tmdb_match_status", "needs_review")
        .not("release_year", "is", null);
      if (countError) throw countError;
      return json({
        processed: (films || []).length,
        matched,
        ambiguous,
        skipped,
        failed,
        remaining: count || 0,
      });
    }

    if (action === "retry_batch") {
      const { data: films, error: filmsError } = await db.from("films")
        .select("id,title_original,title_fa,release_year")
        .in("tmdb_match_status", ["needs_review", "not_found"])
        .lt("tmdb_retry_count", 1)
        .order("id", { ascending: true })
        .limit(Math.min(Math.max(Number(body.batch_size) || 10, 1), 100));
      if (filmsError) throw filmsError;
      let matched = 0, needsReview = 0, notFound = 0, failed = 0;
      for (const film of (films || [])) {
        try {
          const results = await searchForFilm(film, apiKey);
          if (!results.length) {
            await persistCandidates(db, film.id, [], "not_found", null);
            notFound++;
          } else {
            const { ranked, top, confident } = rankCandidates(film, results);
            if (confident && top) {
              await saveDetails(db, film.id, Number(top.movie.id), top.movie.media_type || "movie", apiKey, Number(top.score.toFixed(3)));
              matched++;
            } else {
              await persistCandidates(db, film.id, ranked, "needs_review", top ? Number(top.score.toFixed(3)) : null);
              needsReview++;
            }
          }
          await db.from("films").update({ tmdb_retry_count: 1 }).eq("id", film.id);
        } catch (error) {
          failed++;
          await db.from("films").update({
            tmdb_match_status: "error",
            tmdb_last_error: String(error?.message || error).slice(0, 500),
            tmdb_checked_at: new Date().toISOString(),
            tmdb_retry_count: 1,
          }).eq("id", film.id);
        }
      }
      const { count, error: countError } = await db.from("films")
        .select("id", { count: "exact", head: true })
        .in("tmdb_match_status", ["needs_review", "not_found"])
        .lt("tmdb_retry_count", 1);
      if (countError) throw countError;
      return json({ processed: (films || []).length, matched, needs_review: needsReview, not_found: notFound, failed, remaining: count || 0 });
    }

    if (action === "enrich_batch") {
      const { data: films, error: filmsError } = await db.from("films")
        .select("id,title_original,title_fa,release_year")
        .or("tmdb_match_status.eq.not_checked,and(tmdb_match_status.eq.needs_review,tmdb_checked_at.is.null),and(tmdb_match_status.eq.not_found,tmdb_checked_at.is.null)")
        .order("id", { ascending: true })
        .limit(Math.min(Math.max(Number(body.batch_size) || 10, 1), 100));
      if (filmsError) throw filmsError;
      let matched = 0, needsReview = 0, notFound = 0, failed = 0;
      for (const film of (films || [])) {
        try {
          const results = await searchForFilm(film, apiKey);
          if (!results.length) {
            await persistCandidates(db, film.id, [], "not_found", null);
            notFound++;
            continue;
          }
          const { ranked, top, confident } = rankCandidates(film, results);
          if (confident && top) {
            await saveDetails(db, film.id, Number(top.movie.id), top.movie.media_type || "movie", apiKey, Number(top.score.toFixed(3)));
            matched++;
          } else {
            await persistCandidates(db, film.id, ranked, "needs_review", top ? Number(top.score.toFixed(3)) : null);
            needsReview++;
          }
        } catch (error) {
          failed++;
          await db.from("films").update({
            tmdb_match_status: "error",
            tmdb_last_error: String(error?.message || error).slice(0, 500),
            tmdb_checked_at: new Date().toISOString(),
          }).eq("id", film.id);
        }
      }
      const { count, error: countError } = await db.from("films")
        .select("id", { count: "exact", head: true })
        .or("tmdb_match_status.eq.not_checked,and(tmdb_match_status.eq.needs_review,tmdb_checked_at.is.null),and(tmdb_match_status.eq.not_found,tmdb_checked_at.is.null)");
      if (countError) throw countError;
      return json({
        processed: (films || []).length,
        matched,
        needs_review: needsReview,
        not_found: notFound,
        failed,
        remaining: count || 0,
      });
    }

    return json({ error: "Unsupported action." }, 400);
  } catch (error) {
    return json({ error: String(error?.message || error) }, 500);
  }
});
