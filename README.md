# koreader-flashlight

KOReader 手电筒插件（Flashlight plugin for KOReader），适用于 Kindle 等带前光（阅读灯）的电子墨水设备。

## 功能

- 在主菜单的「工具」(Tools) 分类下增加「手电筒」(Flashlight) 入口
- 打开后整屏变为白色，并把前光亮度调到最大
- 屏幕中间有一个「关闭」(Close) 按钮，点击即可退出
- 在支持多点触控、且开启了双指手势的设备上，**双指同时向下滑动**也可以关闭
- 关闭时自动恢复打开前的亮度（如果之前前光是关闭的，也会恢复为关闭）
- 手电筒开启期间阻止设备进入待机
- 已注册到 Dispatcher，可在「点击与手势」中把任意手势绑定为打开手电筒

按钮和菜单文字使用 KOReader 的翻译系统：界面语言为中文时，按钮显示为「关闭」。

## 安装

1. 把整个 `flashlight.koplugin` 文件夹复制到 KOReader 的插件目录：
   - Kindle: `koreader/plugins/flashlight.koplugin/`
2. 重启 KOReader
3. 在顶部主菜单 → 工具 中找到「手电筒」(Flashlight)

## 兼容性

- 需要 KOReader 较新版本（2023 以后均可）
- 没有前光的设备上也能打开（只显示白屏，不调节亮度）
