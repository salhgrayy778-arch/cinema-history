const streakTypes = ['reading', 'film', 'writing'];
const streakLabels = { reading: 'مطالعه', film: 'تماشای فیلم', writing: 'تحلیل' };
const streakDayNames = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
const streakDate = new Intl.DateTimeFormat('fa-IR-u-ca-persian', { dateStyle: 'full', timeZone: 'UTC' });
const streakShortDate = new Intl.DateTimeFormat('fa-IR-u-ca-persian', { day: 'numeric', month: 'long', timeZone: 'UTC' });
const streakDayNumber = new Intl.DateTimeFormat('fa-IR-u-ca-persian', { day: 'numeric', timeZone: 'UTC' });
const streakUtcDate = date => new Date(date + 'T12:00:00Z');
const streakWeekday = date => (streakUtcDate(date).getUTCDay() + 1) % 7;

function dateShift(date, days) {
  const value = streakUtcDate(date);
  value.setUTCDate(value.getUTCDate() + days);
  return value.toISOString().slice(0, 10);
}

function calculateStreak(plans, tasks, today) {
  const planDates = new Map(plans.filter(plan => plan.plan_date <= today).map(plan => [String(plan.id), plan.plan_date]));
  const firstDate = [...planDates.values()].reduce((first, date) => date < first ? date : first, today);
  const byDate = new Map();
  for (const task of tasks) {
    const date = planDates.get(String(task.plan_id));
    if (!date || task.status !== 'completed' || !streakTypes.includes(task.task_type)) continue;
    if (!byDate.has(date)) byDate.set(date, new Set());
    byDate.get(date).add(task.task_type);
  }
  const doneDays = new Set([...byDate].filter(([, types]) => types.size === streakTypes.length).map(([date]) => date).sort());
  const doneToday = doneDays.has(today);
  let current = 0;
  let through = doneToday ? today : dateShift(today, -1);
  while (doneDays.has(through)) {
    current++;
    through = dateShift(through, -1);
  }
  let best = 0, run = 0, previous;
  for (const date of doneDays) {
    run = previous && dateShift(previous, 1) === date ? run + 1 : 1;
    best = Math.max(best, run);
    previous = date;
  }
  const weekStart = dateShift(today, -streakWeekday(today));
  const recent = [...doneDays].filter(date => date >= dateShift(today, -27)).length;
  return { today, firstDate, byDate, doneDays, doneToday, current, best, lastComplete: previous, weekStart, recent,
    weekCount: [...doneDays].filter(date => date >= weekStart).length };
}

let calendarOffset = 0;
let selectedStreakDate;
let streakOwner;

function renderStreak(stats) {
  if (streakOwner !== state.user?.id) {
    streakOwner = state.user?.id;
    calendarOffset = 0;
    selectedStreakDate = undefined;
  }
  const { today, current, best, doneToday, byDate, weekCount, recent, lastComplete } = stats;
  const done = byDate.get(today)?.size || 0;
  const message = doneToday ? 'امروز کامل شد. هر سه فعالیت ثبت شدند.'
    : current ? 'برای حفظ زنجیره، فعالیت‌های باقی‌مانده را تا پایان امروز ثبت کن.'
    : 'با تکمیل سه فعالیت امروز، یک زنجیرهٔ تازه شروع می‌شود.';
  $('dashboardStreak').innerHTML = `<div><h3>استریک مطالعه</h3><p><strong>${fa(current)} روز</strong> پیاپی <span>· امروز ${fa(done)} از ۳</span></p></div>
    <button class="btn" type="button" data-go="plan">جزئیات استریک</button>`;
  const rulesOpen = $('streakOverview').querySelector('details')?.open;
  $('streakOverview').innerHTML = `
    <div class="streak-heading"><div><h3>استریک مطالعهٔ سینما</h3><p>${streakDate.format(streakUtcDate(today))}</p></div><span class="streak-badge">${doneToday ? '✓ امروز کامل' : fa(done) + ' از ۳ فعالیت'}</span></div>
    <div class="streak-metrics">
      <div><small>استریک فعلی</small><strong>${fa(current)} <span>روز</span></strong></div>
      <div><small>رکورد پیاپی</small><strong>${fa(best)} <span>روز</span></strong></div>
      <div><small>روزهای کامل این هفته</small><strong>${fa(weekCount)} <span>از ۷</span></strong></div>
      <div><small>روزهای کامل در ۲۸ روز اخیر</small><strong>${fa(recent)} <span>از ۲۸</span></strong></div>
    </div>
    <p class="streak-message">${message}</p>
    <p class="streak-meta">آخرین روز کامل: <strong>${lastComplete ? streakShortDate.format(streakUtcDate(lastComplete)) : 'هنوز ثبت نشده'}</strong>
    <span>·</span> روزهای کامل در کل: <strong>${fa(stats.doneDays.size)}</strong></p>
    <details class="streak-rules" ${rulesOpen ? 'open' : ''}><summary>استریک چطور محاسبه می‌شود؟</summary>
      <p>هر تاریخ با ثبت مطالعه، تماشای فیلم و تحلیل در برنامهٔ همان روز کامل می‌شود. چند فعالیت از یک نوع فقط یک‌بار شمرده می‌شوند. روز ناقص پس از پایان روز زنجیره را قطع می‌کند. مرز هر روز نیمه‌شب به وقت دستگاه است و هفته از شنبه شروع می‌شود.</p>
    </details>`;
  const target = [3, 7, 14, 30, 60, 100, 180, 365].find(goal => goal > current) ?? (Math.floor(current / 100) + 1) * 100;
  const nextRecord = best + 1;
  $('streakGoal').innerHTML = `<div class="streak-heading"><h3>هدف بعدی: ${fa(target)} روز پیاپی</h3><span>${fa(target - current)} روز باقی مانده</span></div>
    <progress max="${target}" value="${current}" aria-label="پیشرفت تا هدف بعدی"></progress>
    <p>${fa(nextRecord - current)} روز تا رکورد تازهٔ ${fa(nextRecord)}روزه</p>`;
  renderStreakCalendar(stats);
}

function renderStreakCalendar(stats) {
  const { today, byDate } = stats;
  const start = dateShift(stats.weekStart, -21 - calendarOffset * 28);
  const end = dateShift(start, 27);
  const lastDate = end > today ? today : end;
  const selected = selectedStreakDate >= start && selectedStreakDate <= lastDate ? selectedStreakDate : lastDate;
  const cells = Array.from({ length: 28 }, (_, index) => {
    const date = dateShift(start, index);
    const count = byDate.get(date)?.size || 0;
    const label = streakDate.format(streakUtcDate(date));
    const status = count === 3 ? '✓' : count ? fa(count) + '/۳' : '–';
    if (date > today) return `<span class="streak-cell future" title="${label}">${streakDayNumber.format(streakUtcDate(date))}</span>`;
    return `<button type="button" class="streak-cell level-${count}" data-streak-date="${date}" aria-pressed="${date === selected}" ${date === today ? 'aria-current="date"' : ''} aria-label="${label}، ${fa(count)} از ۳ فعالیت"><strong>${streakDayNumber.format(streakUtcDate(date))}</strong><small>${status}</small></button>`;
  }).join('');
  $('streakCalendar').innerHTML = `<div class="streak-heading"><div><h3>تقویم فعالیت</h3><p>${streakShortDate.format(streakUtcDate(start))} تا ${streakShortDate.format(streakUtcDate(end))}</p></div>
    <div class="streak-nav"><button class="btn small" type="button" data-streak-offset="1" ${start <= stats.firstDate ? 'disabled' : ''}>قدیمی‌تر</button><button class="btn small" type="button" data-streak-offset="-1" ${calendarOffset === 0 ? 'disabled' : ''}>جدیدتر</button></div></div>
    <div class="streak-calendar-grid">${streakDayNames.map(day => `<span class="streak-weekday" title="${day}">${day.slice(0, 1)}</span>`).join('')}${cells}</div>
    <p class="streak-meta">✓ کامل · ۱/۳ یا ۲/۳ ناقص · – بدون فعالیت کامل‌شده</p>
    <div id="streakDayDetail" class="streak-detail" aria-live="polite"></div>`;
  renderStreakDay(stats, selected);
}

function renderStreakDay(stats, date) {
  const types = stats.byDate.get(date) || new Set();
  $('streakDayDetail').innerHTML = `<strong>${streakDate.format(streakUtcDate(date))}</strong>
    <ul>${streakTypes.map(type => `<li class="${types.has(type) ? 'complete' : ''}">${streakLabels[type]} · ${types.has(type) ? 'ثبت شد' : 'تکمیل نشده'}</li>`).join('')}</ul>`;
}

document.getElementById('streakCalendar').addEventListener('click', event => {
  const button = event.target.closest('button');
  if (!button || $('appView').dataset.loadedUser !== state.user?.id) return;
  const stats = dailyRoutineStats();
  if (button.dataset.streakDate) {
    selectedStreakDate = button.dataset.streakDate;
    for (const cell of $('streakCalendar').querySelectorAll('[data-streak-date]')) {
      cell.setAttribute('aria-pressed', String(cell === button));
    }
    renderStreakDay(stats, selectedStreakDate);
  } else if (button.dataset.streakOffset) {
    calendarOffset += Number(button.dataset.streakOffset);
    selectedStreakDate = undefined;
    renderStreakCalendar(stats);
    const nav = $('streakCalendar').querySelector('[data-streak-offset="' + button.dataset.streakOffset + '"]');
    (nav.disabled ? $('streakCalendar').querySelector('[data-streak-offset="1"]') : nav).focus();
  }
});
