# HTML Prototypes

高保真交互原型、线框和设计系统预览统一放在本目录，每个原型使用独立子目录：

```text
docs/product/design/prototypes/<slug>/
├── index.html
├── README.md
├── prototype-manifest.json
├── assets/
└── evidence/
```

开始前运行：

```bash
bash scripts/util-select-agent-profiles.sh \
  --surface <admin|data|brand|standard|mobile> \
  --stack <react|other> \
  --motion <none|micro|rich|advanced> \
  --phase <plan|build|review> \
  --artifact <prototype|wireframe|design-system>
```

该路由只加载 `ui-prototype-html` 和 `baoyu-design-prototyping`。原型必须通过 localhost 浏览器验证，但它不是生产实现，也不能截图后替代 README 正式图片。用户确认后，真实代码任务重新使用 `--artifact implementation` 选择生产 UI Profile。
