# 将 Pickbazar React 上传到 GitHub

按下面步骤在 GitHub 上创建仓库并把本地项目推上去。

---

## 一、在 GitHub 上创建仓库

1. 登录 [GitHub](https://github.com)，右上角点击 **+** → **New repository**。
2. 填写：
   - **Repository name**：例如 `pickbazar-react`（或你喜欢的名字）。
   - **Description**：可选，如 `Pickbazar 电商全栈项目`。
   - **Public** / **Private**：按需选择。
   - **不要**勾选 “Add a README file”或 “Add .gitignore”（本地已有）。
3. 点击 **Create repository**。
4. 创建完成后，记下仓库地址，例如：
   - HTTPS：`https://github.com/你的用户名/pickbazar-react.git`
   - SSH：`git@github.com:你的用户名/pickbazar-react.git`

---

## 二、在本地初始化 Git 并推送

在项目根目录（`pickbazar-react` 文件夹内）打开终端（PowerShell 或 CMD），依次执行：

### 1. 初始化仓库

```bash
git init
```

### 2. 添加所有文件（.gitignore 已排除 node_modules、.env 等）

```bash
git add .
```

### 3. 首次提交

```bash
git commit -m "Initial commit: Pickbazar React monorepo"
```

### 4. 设置主分支名称（可选，GitHub 默认主分支为 main）

```bash
git branch -M main
```

### 5. 添加远程仓库并推送

把下面的地址换成你在「一」里创建的仓库地址：

**使用 HTTPS：**

```bash
git remote add origin https://github.com/你的用户名/pickbazar-react.git
git push -u origin main
```

**使用 SSH（若已配置 SSH 密钥）：**

```bash
git remote add origin git@github.com:你的用户名/pickbazar-react.git
git push -u origin main
```

推送时若提示登录，按 GitHub 要求输入用户名、密码或 **Personal Access Token**（HTTPS 推荐用 Token，密码可能已不可用）。

---

## 三、之后更新代码到 GitHub

修改代码后，在项目根目录执行：

```bash
git add .
git commit -m "简短说明本次修改"
git push
```

---

## 四、若已存在远程仓库（例如从别处克隆）

若本地是从别人仓库克隆的，想改成你自己的 GitHub 仓库：

```bash
# 查看当前远程
git remote -v

# 删除原有 origin（如有）
git remote remove origin

# 添加你的 GitHub 仓库
git remote add origin https://github.com/你的用户名/pickbazar-react.git
git push -u origin main
```

---

## 五、注意事项

- **不要**把 `.env` 或带密钥的文件提交上去；项目已通过 `.gitignore` 忽略 `.env`、`.env.local` 等。
- 部署或协作时，在服务器或他人电脑上复制 `.env.template` 为 `.env` 再填写实际配置。
- 若使用 Hostinger 的「从 GitHub 部署」，在 hPanel 里连接的就是这里创建的仓库。
