const article = document.querySelector('.tutorial');
const toc = document.querySelector('#toc');
const progress = document.querySelector('.reading-progress span');
const headings = [...article.querySelectorAll('h2, h3')];

headings.forEach((heading, index) => {
  const id = `section-${index + 1}`;
  heading.id = id;
  const link = document.createElement('a');
  link.href = `#${id}`;
  link.textContent = heading.textContent;
  link.className = `level-${heading.tagName.slice(1)}`;
  toc.append(link);
});

document.querySelector('#section-count').textContent = `${article.querySelectorAll('h2').length} 个章节`;
const tocLinks = [...toc.querySelectorAll('a')];

function updateReadingState() {
  const height = document.documentElement.scrollHeight - window.innerHeight;
  progress.style.width = `${height > 0 ? (window.scrollY / height) * 100 : 0}%`;
  let active = headings[0];
  for (const heading of headings) if (heading.getBoundingClientRect().top < 155) active = heading;
  tocLinks.forEach((link) => link.classList.toggle('active', link.hash === `#${active?.id}`));
}
window.addEventListener('scroll', updateReadingState, { passive: true });
updateReadingState();

const themeButton = document.querySelector('#theme-toggle');
const savedTheme = localStorage.getItem('codex-tutorial-theme');
if (savedTheme === 'light') document.body.classList.add('light');
themeButton.addEventListener('click', () => {
  document.body.classList.toggle('light');
  localStorage.setItem('codex-tutorial-theme', document.body.classList.contains('light') ? 'light' : 'dark');
});

const fontButton = document.querySelector('#font-toggle');
fontButton.addEventListener('click', () => {
  document.body.classList.toggle('large-text');
  document.documentElement.style.setProperty('--article-size', document.body.classList.contains('large-text') ? '20px' : '18px');
});
