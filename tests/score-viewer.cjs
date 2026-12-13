const assert = require('node:assert/strict');
const { chromium, webkit } = require('playwright');

// The listening site's text viewer must keep the listener on the page and show every score file.
const multipart = [
  { name: 'Nebula', playlist: 'nebula.txt', entries: ['Theme', 'Answer', 'Clearing', 'Dance', 'Horizon', 'Cradle', 'Line', 'Return'] },
  { name: 'Solstice', playlist: 'solstice.txt', entries: ['Widow', 'Lion', 'Finale'] },
  { name: 'Blazing Rides', playlist: 'blazing-rides.txt', entries: ['Oath', 'Riders', 'Return', 'Ascent'] },
];
const standalone = ['Attic', 'Chapel', 'Cloister', 'Lantern', 'Mirage', 'Shore', 'Tide'];

async function checkViewer(site) {
  const browser = await (process.env.SCORE_BROWSER === 'webkit' ? webkit : chromium).launch();
  try {
    const page = await browser.newPage();
    page.setDefaultTimeout(4000);
    await page.goto(site);
    const siteURL = page.url();

    async function checkText(dialog, url) {
      const name = url.pathname.split('/').pop();
      const raw = await page.request.get(url.href);
      assert.equal(raw.status(), 200, url.href);
      const code = dialog.getByLabel(name, { exact: true });
      await code.waitFor({ state: 'visible' });
      assert.equal(await code.textContent(), await raw.text(), name);
      assert.equal(page.url(), siteURL);
      console.log(`${await dialog.getByRole('heading', { level: 2 }).textContent()}: ${name} matches the published text; listening page unchanged`);
    }

    for (const { name, playlist, entries } of multipart) {
      const trigger = name === 'Blazing Rides'
        ? page.getByRole('link', { name: 'Read Blazing Rides as it is written' })
        : page.getByRole('region', { name }).getByRole('link', { name: 'Read it as text' });
      const url = new URL(await trigger.getAttribute('href'), siteURL);
      assert.equal(url.pathname.split('/').pop(), playlist);
      await trigger.press('Enter');
      const dialog = page.getByRole('dialog', { name });
      const choices = dialog.getByRole('group', { name: 'Score files' }).getByRole('button');
      await checkText(dialog, url);
      assert.deepEqual(await choices.allTextContents(), ['Playlist', ...entries.map((entry, index) => `${index + 1} · ${entry}`)]);
      const selected = dialog.getByRole('group', { name: 'Score files' }).getByRole('button', { pressed: true });
      assert.deepEqual(await selected.allTextContents(), ['Playlist']);
      for (let i = 1; i <= entries.length; i++) {
        await choices.nth(i).click();
        await checkText(dialog, new URL(`../pieces/${playlist.replace('.txt', `-${i}.txt`)}`, url));
        assert.deepEqual(await selected.allTextContents(), [`${i} · ${entries[i - 1]}`]);
      }
      await choices.first().click();
      await checkText(dialog, url);
      assert.deepEqual(await selected.allTextContents(), ['Playlist']);
      await page.keyboard.press('Escape');
      await dialog.waitFor({ state: 'hidden' });
      assert.equal(await trigger.evaluate(link => link === document.activeElement), true, `${name}: Escape returns focus`);
    }

    for (const name of standalone) {
      const trigger = page.getByRole('link', { name: `Read ${name} as it is written` });
      const url = new URL(await trigger.getAttribute('href'), siteURL);
      assert.equal(url.pathname.split('/').pop(), `${name.toLowerCase()}.txt`);
      await trigger.click();
      const dialog = page.getByRole('dialog', { name });
      await checkText(dialog, url);
      assert.equal(await dialog.getByRole('group', { name: 'Score files' }).count(), 0);
      await dialog.getByRole('button', { name: 'Close' }).click();
      await dialog.waitFor({ state: 'hidden' });
    }
  } finally {
    await browser.close();
  }
}

checkViewer(process.argv[2] || 'http://127.0.0.1:8000/').catch(error => {
  console.error(error);
  process.exitCode = 1;
});
