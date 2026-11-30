(() => {
  const app = $('appView');
  const account = $('accountDialog');
  const menu = $('mobileMenu');
  const search = $('cinemaSearch');
  const query = $('globalSearch');
  const status = $('globalSearchStatus');
  const results = $('globalSearchResults');
  const primaryPages = new Set(['dashboard', 'chapters', 'films']);

  function navigate(page, focus = true) {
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
    if (page === 'films' && typeof renderFilms === 'function') renderFilms();
    if (focus) {
      const heading = destination.querySelector('h2');
      heading.tabIndex = -1;
      heading.focus({ preventScroll: true });
      window.scrollTo(0, 0);
    }
  }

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
      .replace(/[۰-۹٠-٩]/gu, digit => String(digit.charCodeAt(0) & 15))
      .replace(/\s+/gu, ' ').trim();
  }

  function openRecord(page, selector, id) {
    const view = {
      chapters: ['chapterSearch', 'chapterStatusFilter', renderChapters],
      films: ['filmSearch', 'filmFilter', renderFilms],
      notes: ['noteSearch', null, renderNotes],
      glossary: ['glossarySearch', null, renderTerms],
    };
    const [input, filter, render] = view[page];
    if ($(input).value || (filter && $(filter).value !== 'all')) {
      $(input).value = '';
      if (filter) $(filter).value = 'all';
      render();
    }
    search.close();
    navigate(page);
    if (page === 'films' && id && typeof window.revealFilmRecord === 'function') window.revealFilmRecord(id);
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

    const matches = [];
    const add = (page, kind, label, category, id, extra) => {
      if (!normalize([label, ...extra].join(' ')).includes(needle)) return;
      matches.push({ page, id, label, category, selector: `[data-${kind}="${CSS.escape(String(id))}"]` });
    };
    for (const chapter of state.chapters) {
      add('chapters', 'search-chapter', chapter.title_fa, 'فصل کتاب', chapter.id,
        [chapter.chapter_number, chapter.title_original, chapter.start_page_printed, chapter.historical_period]);
    }
    for (const section of state.chapterSections) {
      add('chapters', 'search-section', section.title_fa, 'بخش کتاب', section.id,
        [section.start_page_printed, section.end_page_printed]);
    }
    for (const film of state.films) {
      add('films', 'film-card', film.title_fa || film.title_original, 'فیلم', film.id,
        [film.title_original, film.director, film.tmdb_director, film.country, film.release_year]);
    }
    for (const note of state.notes) {
      add('notes', 'search-note', note.title, 'یادداشت', note.id, [note.content, note.category, ...(note.tags || [])]);
    }
    for (const term of state.terms) {
      add('glossary', 'search-term', [term.term, term.term_fa].filter(Boolean).join(' · '), 'واژه‌نامه', term.id, [term.definition]);
    }

    const limit = 30;
    status.textContent = matches.length > limit
      ? `نمایش ${fa(limit)} از ${fa(matches.length)} نتیجه. برای محدود کردن نتایج، عبارت دقیق‌تری بنویس.`
      : matches.length ? `${fa(matches.length)} نتیجه` : 'نتیجه‌ای پیدا نشد.';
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
