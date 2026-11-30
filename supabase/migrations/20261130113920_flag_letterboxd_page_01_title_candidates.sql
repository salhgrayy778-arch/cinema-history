update private.letterboxd_list_import_staging
set match_status='needs_review',
    source_note=source_note || ' Exact-title candidate(s) exist in public.films; release year is absent from the accessible list snapshot, so no automatic match was made.',
    updated_at=now()
where source_list_lid='gRHOk'
  and source_position in (14,26,39,41,47,54,84,91);
