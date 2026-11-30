(() => {
  const app = $('appView');
  const account = $('accountDialog');
  const menu = $('mobileMenu');
  const search = $('cinemaSearch');
  const query = $('globalSearch');
  const status = $('globalSearchStatus');
  const results = $('globalSearchResults');
  const primaryPages = new Set(['dashboard', 'chapters', 'films']);
  const knownPages = new Set(['dashboard', 'chapters', 'sessions', 'notes', 'glossary', 'films', 'plan']);

  function navigate(page, focus = true, syncHash = true) {
    const destination = $('page-' + page);
    if (!destination) return;
    for (const section of app.querySelectorAll('.page')) {
      section.classList.toggle('hidden', section !== destination);
    }
    for (const button of app.querySelectorAll('#nav [data-page], #mobileNav [data-go], #openMobileMenu')) {
      const active = (button.dataset.page || button.dataset.go) === page ||
        (button.id === 'openMobileMenu' && !primaryPages.has(page));
      button.classList.toggle('active', active);
      if (active) button.setAttribute('aria-current', 'page');
      else button.removeAttribute('aria-current');
    }
    if (page === 'films' && window.filmRenderDirty !== false && typeof renderFilms === 'function') renderFilms();
    if (syncHash && location.hash !== '#' + page) history.pushState(null, '', '#' + page);
    if (focus) {
      const heading = destination.querySelector('h2');
      heading.tabIndex = -1;
      heading.focus({ preventScroll: true });
      window.scrollTo(0, 0);
    }
  }

  window.addEventListener('popstate', () => {
    const page = location.hash.slice(1);
    if (knownPages.has(page)) navigate(page, false, false);
  });
  window.addEventListener('hashchange', () => {
    const page = location.hash.slice(1);
    if (knownPages.has(page)) navigate(page, false, false);
  });
  const initialPage = location.hash.slice(1);
  if (knownPages.has(initialPage)) navigate(initialPage, false, false);

  app.addEventListener('click', event => {
    const button = event.target.closest('[data-go], #nav [data-page]');
    if (!button) return;
    if (menu.open) menu.close();
    navigate(button.dataset.go || button.dataset.page);
  });

  $('openMobileMenu').addEventListener('click', () => menu.showModal());
  $('openAccount').addEventListener('click', () => account.showModal());
  for (const id of ['changePasswordBtn', 'signOutBtn']) {
    $(id).addEventListener('click', () => account.close());
  }

  function normalize(value) {
    return String(value ?? '').normalize('NFKC').toLocaleLowerCase('fa')
      .replace(/[يى]/gu, 'ی').replace(/ك/gu, 'ک')
      .replace(/[\u064b-\u065f\u0670]/gu, '').replace(/[\u200c\u200d]/gu, ' ')
      .replace(/پراید/gu, 'پرایت').replace(/[’'"]/gu, ' ')
      .replace(/[،,؛;:!?؟.()\[\]{}]/gu, ' ')
      .replace(/[۰-۹٠-٩]/gu, digit => String(digit.charCodeAt(0) & 15))
      .replace(/\s+/gu, ' ').trim();
  }
  async function openRecord(page, selector, id) {
    const view = {
      chapters: ['chapterSearch', 'chapterStatusFilter', renderChapters],
      films: ['filmSearch', 'filmFilter', renderFilms, 'filmChapterFilter'],
      notes: ['noteSearch', null, renderNotes],
      glossary: ['glossarySearch', null, renderTerms],
    };
    const [input, filter, render, extraFilter] = view[page];
    if ($(input).value || (filter && $(filter).value !== 'all') || (extraFilter && $(extraFilter).value !== 'all')) {
      $(input).value = '';
      if (filter) $(filter).value = 'all';
      if (extraFilter) $(extraFilter).value = 'all';
      if (page !== 'films') render();
    }
    search.close();
    if (page === 'films' && id && typeof window.revealFilmRecord === 'function') {
      window.filmRenderDirty = false;
      navigate(page);
      await window.revealFilmRecord(id);
    } else navigate(page);
    const record = app.querySelector(selector);
    if (!record) return;
    let parent = record.parentElement;
    while (parent && parent !== app) {
      if (parent.tagName === 'DETAILS') parent.open = true;
      parent = parent.parentElement;
    }
    record.tabIndex = -1;
    record.focus({ preventScroll: true });
    record.scrollIntoView({ block: 'start' });
  }

  let cachedIndex = null;
  let cachedRefs = null;
  let cachedUserId = null;
  function getSearchIndex() {
    const refs = [state.chapters, state.chapterSections, state.films, state.notes, state.terms];
    if (cachedIndex && cachedUserId === state.user?.id && cachedRefs.every((ref, index) => ref === refs[index])) return cachedIndex;
    const items = [];
    const add = (page, kind, label, category, id, extra = []) => {
      const searchable = normalize([label, ...extra].filter(Boolean).join(' '));
      const selector = '[data-' + kind + '="' + CSS.escape(String(id)) + '"]';
      items.push({ page, id, label, category, selector, searchable });
    };
    for (const chapter of state.chapters) {
      add('chapters', 'search-chapter', chapter.title_fa, 'فصل کتاب', chapter.id,
        [chapter.chapter_number, chapter.title_original, chapter.start_page_printed, chapter.historical_period]);
    }
    const chaptersById = new Map(state.chapters.map(chapter => [Number(chapter.id), chapter]));
    for (const section of state.chapterSections) {
      const chapter = chaptersById.get(Number(section.chapter_id));
      add('chapters', 'search-section', section.title_fa, 'بخش کتاب', section.id,
        [chapter?.title_fa, section.title_original, section.start_page_printed, section.end_page_printed]);
    }
    for (const film of state.films) {
      add('films', 'film-card', film.title_fa || film.title_original, 'فیلم', film.id,
        [film.title_original, film.tmdb_title, film.tmdb_original_title, film.director, film.tmdb_director, film.tmdb_created_by, film.country, film.release_year,
          ...(film.tmdb_genres || []).map(item => item.name), ...(film.tmdb_networks || []).map(item => item.name)]);
    }
    for (const note of state.notes) {
      add('notes', 'search-note', note.title, 'یادداشت', note.id, [note.content, note.category, ...(note.tags || [])]);
    }
    for (const term of state.terms) {
      add('glossary', 'search-term', [term.term, term.term_fa].filter(Boolean).join(' · '), 'واژه‌نامه', term.id, [term.definition]);
    }
    cachedIndex = items;
    cachedRefs = refs;
    cachedUserId = state.user?.id || null;
    return cachedIndex;
  }

  function renderSearch() {
    results.replaceChildren();
    const needle = normalize(query.value);
    if (!needle) {
      status.textContent = 'برای جست‌وجو عبارتی وارد کن.';
      return;
    }
    if (!state.user || app.dataset.loadedUser !== state.user.id) {
      status.textContent = 'پس از همگام‌سازی دفتر دوباره جست‌وجو کن.';
      return;
    }
    const matches = getSearchIndex().filter(item => item.searchable.includes(needle));
    const limit = 30;
    status.textContent = matches.length > limit
      ? 'نمایش ' + fa(limit) + ' از ' + fa(matches.length) + ' نتیجه. برای محدود کردن نتایج، عبارت دقیق‌تری بنویس.'
      : matches.length ? fa(matches.length) + ' نتیجه' : 'نتیجه‌ای پیدا نشد.';
    for (const match of matches.slice(0, limit)) {
      const button = document.createElement('button');
      const category = document.createElement('small');
      button.type = 'button';
      button.className = 'search-result';
      category.textContent = match.category;
      button.append(match.label, category);
      button.addEventListener('click', () => {
        if (state.user && app.dataset.loadedUser === state.user.id) openRecord(match.page, match.selector, match.id);
      });
      results.append(button);
    }
  }
  for (const id of ['desktopSearch', 'mobileSearch']) {
    $(id).addEventListener('click', () => {
      search.showModal();
      renderSearch();
    });
  }
  query.addEventListener('input', renderSearch);
  search.addEventListener('close', () => {
    query.value = '';
    results.replaceChildren();
  });
  new MutationObserver(() => {
    if (!app.classList.contains('hidden')) return;
    if (search.open) search.close();
    if (menu.open) menu.close();
  }).observe(app, { attributes: true, attributeFilter: ['class'] });
})();
