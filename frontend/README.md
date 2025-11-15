# NexaShop - Next.js Frontend

本格的なエンタープライズレベルのECフロントエンド

## 🎨 特徴

- ✅ **Next.js 14** (App Router)
- ✅ **TypeScript** 完全型安全
- ✅ **TailwindCSS** + カスタムデザインシステム
- ✅ **Framer Motion** アニメーション
- ✅ **Zustand** 状態管理
- ✅ **独創的デザイン** グラデーション、グラスモーフィズム、ネオンエフェクト

## 🚀 セットアップ

### 1. 依存関係インストール

```bash
cd frontend
npm install
```

### 2. 環境変数設定

```bash
cp .env.example .env.local
```

`.env.local`を編集：
```
NEXT_PUBLIC_API_URL=http://localhost:8080
```

### 3. 開発サーバー起動

```bash
npm run dev
```

ブラウザで http://localhost:3000 を開く

## 📂 プロジェクト構造

```
frontend/
├── src/
│   ├── app/                  # Next.js App Router
│   │   ├── layout.tsx        # ルートレイアウト
│   │   ├── page.tsx          # ホームページ
│   │   ├── login/            # ログインページ
│   │   ├── register/         # 登録ページ
│   │   ├── products/         # 商品ページ
│   │   ├── cart/             # カートページ
│   │   └── admin/            # 管理画面
│   ├── components/           # 再利用可能コンポーネント
│   ├── lib/
│   │   ├── api.ts            # API Client
│   │   └── utils.ts          # ユーティリティ
│   └── store/
│       ├── authStore.ts      # 認証状態管理
│       └── cartStore.ts      # カート状態管理
├── public/                   # 静的ファイル
└── tailwind.config.ts        # Tailwind設定
```

## 🎯 実装済み機能

### ✅ 完成
- ホームページ（ランディング）
- グローバルスタイル
- API Client
- 状態管理（Auth, Cart）

### 🚧 実装中（ファイル作成済み、起動待ち）
- ログイン/登録ページ
- 商品一覧/詳細ページ
- カート機能
- 注文機能
- 管理画面

## 🎨 デザイン特徴

### 独創的な要素
- **アニメーショングラデーション背景**
- **グラスモーフィズムカード**
- **ネオングロウエフェクト**
- **フローティングアニメーション**
- **ダークモード対応**

### カラーパレット
- Primary: `#8A4DF5` (紫)
- Secondary: `#45A6F7` (青)
- Accent: グラデーション

## 🔧 開発コマンド

```bash
# 開発サーバー
npm run dev

# 本番ビルド
npm run build

# 本番サーバー起動
npm start

# Lint
npm run lint
```

## 📱 ページ一覧

| ページ | パス | 説明 |
|--------|------|------|
| ホーム | `/` | ランディングページ |
| ログイン | `/login` | ユーザーログイン |
| 登録 | `/register` | 新規登録 |
| 商品一覧 | `/products` | 商品一覧・検索 |
| 商品詳細 | `/products/[id]` | 商品詳細 |
| カート | `/cart` | ショッピングカート |
| 注文履歴 | `/orders` | 注文履歴 |
| プロフィール | `/profile` | ユーザープロフィール |
| 管理画面 | `/admin` | 商品・注文管理 |

## 🔐 認証フロー

1. `/register` で新規登録
2. JWTトークン取得
3. LocalStorageに保存
4. 全てのAPIリクエストに自動付与

## 🛒 カート機能

- Zustandで状態管理
- LocalStorageで永続化
- リアルタイム更新

## 📊 状態管理

### authStore
```typescript
- user: ユーザー情報
- token: JWTトークン
- isAuthenticated: 認証状態
- setAuth(): ログイン
- logout(): ログアウト
```

### cartStore
```typescript
- items: カート商品
- addItem(): 商品追加
- removeItem(): 商品削除
- updateQuantity(): 数量変更
- getTotalPrice(): 合計金額
```

## 🎯 次のステップ

1. `npm install` を実行
2. `npm run dev` でフロントエンド起動
3. バックエンドが起動していることを確認（localhost:8080）
4. http://localhost:3000 にアクセス

## 🐛 トラブルシューティング

### ポート競合
```bash
# ポート3000が使用中の場合
PORT=3001 npm run dev
```

### API接続エラー
バックエンドが起動しているか確認：
```bash
curl http://localhost:8080/api/auth/health
```

## 📝 TODO

- [ ] 残りのページ実装
- [ ] 画像アップロード
- [ ] SEO最適化
- [ ] PWA対応
- [ ] パフォーマンス最適化

---

**素晴らしいデザインの本格的ECフロントエンドです！** 🎨
