/**
 * 所有需要后续绑定的外部地址，只在这里维护。
 * 当前 null = 尚未提供，页面显示「待绑定」，不会生成虚构链接。
 * 仓库仅支持 https://github.com/用户名/仓库名；演示网址支持 HTTPS。
 */
export const siteConfig = {
  name: '技能书房',
  englishName: 'The Skill Library',
  version: '4.0',
  repository: 'https://github.com/yuliye0409-hue/the-skill-library',
  url: 'https://yuliye0409-hue.github.io/the-skill-library/',
  profile: {
    github: 'https://github.com/yuliye0409-hue',
    email: null,
    bilibili: null,
    xiaohongshu: null,
  },
  projects: {
    'ai-question-notebook': { repository: 'https://github.com/yuliye0409-hue/ai-question-notebook', demo: 'https://yuliye0409-hue.github.io/ai-question-notebook/' },
    'prompt-tool': { repository: 'https://github.com/yuliye0409-hue/Prompt-Tool', demo: null, download: 'https://github.com/yuliye0409-hue/Prompt-Tool/archive/refs/heads/main.zip' },
  },
  skills: {
    'nano-banana-product-swap': 'https://github.com/yuliye0409-hue/the-skill-library',
    'ecommerce-sku-template-swap': 'https://github.com/yuliye0409-hue/the-skill-library',
    'office-keyboard-mouse-tvc': 'https://github.com/yuliye0409-hue/the-skill-library',
    'copywriting-master': 'https://github.com/yuliye0409-hue/the-skill-library',
    'amazon-keyboard-video-v8': 'https://github.com/yuliye0409-hue/the-skill-library',
    'brand-design-fullcase-workflow': 'https://github.com/yuliye0409-hue/the-skill-library',
  },
};
