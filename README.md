<!-- # 🚀 Shahzad Ahmad - Portfolio Project

[![Flutter](https://img.shields.io/badge/Flutter-3.5.1-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.5.1-0175C2?logo=dart)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase)](https://supabase.com)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

A comprehensive portfolio management system featuring a **Flutter mobile admin panel** and a **responsive web frontend**. Manage your projects, blogs, and portfolio content dynamically through a secure mobile app, while showcasing your work on a sleek, professional website.

---

## 📋 Table of Contents

- [Overview](#-overview)
- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
  - [Prerequisites](#prerequisites)
  - [Backend Setup (Supabase)](#backend-setup-supabase)
  - [Flutter Admin Panel](#flutter-admin-panel)
  - [Web Frontend](#web-frontend)
- [Screenshots](#-screenshots)
- [Database Schema](#-database-schema)
- [API Endpoints](#-api-endpoints)
- [Contributing](#-contributing)
- [License](#-license)
- [Contact](#-contact)

---

## 🎯 Overview

This project consists of two main components:

### 1. **Flutter Admin Panel** (`shahzad_portfolio/`)
A cross-platform mobile application for managing your portfolio content on-the-go:
- **Authentication**: Secure email/password login via Supabase Auth
- **Projects Management**: Add, edit, delete, and organize projects with images
- **Blog Management**: Create, update, and publish blog posts
- **Real-time Sync**: Instant synchronization with Supabase backend
- **Image Upload**: Upload and manage project/blog images

### 2. **Web Frontend** (`web_frontend/`)
A modern, responsive portfolio website built with HTML, CSS, and JavaScript:
- **About Section**: Professional bio and skills showcase
- **Resume**: Education, experience, and certifications
- **Portfolio**: Dynamic project gallery fetched from Supabase
- **Blog**: Latest articles and insights
- **Contact Form**: Get in touch functionality
- **Responsive Design**: Mobile-first, adaptive layout

---

## ✨ Features

### Flutter Admin Panel
- ✅ **Secure Authentication** - Email/password login with session management
- ✅ **Projects CRUD** - Complete create, read, update, delete operations
- ✅ **Blog Management** - Write and manage blog posts with rich content
- ✅ **Image Picker** - Upload images directly from device camera or gallery
- ✅ **Real-time Updates** - Changes reflect instantly on the web frontend
- ✅ **User-friendly UI** - Material Design with intuitive navigation
- ✅ **Offline Support** - Basic caching for better performance

### Web Frontend
- ✅ **Responsive Design** - Optimized for mobile, tablet, and desktop
- ✅ **Dynamic Content** - Portfolio and blog data loaded from Supabase
- ✅ **Smooth Animations** - Professional page transitions and interactions
- ✅ **SEO Optimized** - Proper meta tags and semantic HTML
- ✅ **Fast Loading** - Optimized assets and lazy loading
- ✅ **Contact Form** - Integrated email functionality
- ✅ **Social Links** - Connect via LinkedIn, GitHub, etc.

---

## 🛠️ Tech Stack

### Flutter Admin Panel
| Technology | Purpose |
|-----------|---------|
| **Flutter 3.5.1** | Cross-platform mobile framework |
| **Dart 3.5.1** | Programming language |
| **Supabase Flutter** | Backend-as-a-Service (Auth, Database, Storage) |
| **Image Picker** | Media selection from device |
| **Material Design** | UI components and theming |

### Web Frontend
| Technology | Purpose |
|-----------|---------|
| **HTML5** | Structure and semantics |
| **CSS3** | Styling and animations |
| **JavaScript (ES6+)** | Interactivity and dynamic content |
| **Supabase JS** | API client for data fetching |
| **Ionicons** | Icon library |
| **Google Fonts** | Custom typography (Poppins) |

### Backend (Supabase)
| Service | Purpose |
|---------|---------|
| **PostgreSQL** | Relational database |
| **Auth** | User authentication & authorization |
| **Storage** | Image and file hosting |
| **Realtime** | Live data synchronization |
| **Row Level Security** | Data access control |

---

## 📁 Project Structure

```
my_portfolio/
├── shahzad_portfolio/          # Flutter Admin Panel
│   ├── lib/
│   │   ├── main.dart          # App entry point
│   │   ├── HomeScreen.dart    # Admin dashboard
│   │   ├── projects_screen.dart
│   │   ├── add_project.dart
│   │   ├── edit_project.dart
│   │   ├── blog_list_screen.dart
│   │   ├── blog_form_screen.dart
│   │   ├── blog_model.dart
│   │   ├── blog_service.dart
│   │   └── auth/
│   │       └── auth_gate.dart # Authentication logic
│   ├── android/               # Android-specific code
│   ├── ios/                   # iOS-specific code
│   ├── web/                   # Web build output
│   ├── pubspec.yaml           # Flutter dependencies
│   └── README.md
│
├── web_frontend/              # Portfolio Website
│   ├── index.html            # Main HTML file
│   ├── assets/
│   │   ├── css/
│   │   │   └── style.css     # Main stylesheet
│   │   ├── js/
│   │   │   └── script.js     # JavaScript logic
│   │   └── images/           # Static images
│   └── website-demo-image/   # Screenshots
│
└── README.md                 # This file
```

---

## 🚀 Getting Started

### Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.5.1 or higher) - [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Dart SDK** (3.5.1 or higher) - Included with Flutter
- **Android Studio** / **Xcode** - For mobile development
- **VS Code** or **Android Studio** - Recommended IDEs
- **Git** - Version control
- **Node.js** (Optional) - For local web server

### Backend Setup (Supabase)

#### 1. Create a Supabase Project
1. Go to [Supabase](https://supabase.com) and create a free account
2. Create a new project and note your **Project URL** and **Anon Key**

#### 2. Set Up Database Tables

Run these SQL commands in the Supabase SQL Editor:

```sql
-- Projects Table
CREATE TABLE projects (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  description TEXT,
  image_url TEXT,
  github_url TEXT,
  live_url TEXT,
  technologies TEXT[],
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Blogs Table
CREATE TABLE blogs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  title TEXT NOT NULL,
  content TEXT NOT NULL,
  excerpt TEXT,
  image_url TEXT,
  author TEXT DEFAULT 'Shahzad Ahmad',
  published BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE projects ENABLE ROW LEVEL SECURITY;
ALTER TABLE blogs ENABLE ROW LEVEL SECURITY;

-- Public read access
CREATE POLICY "Public projects are viewable by everyone"
ON projects FOR SELECT
USING (true);

CREATE POLICY "Public blogs are viewable by everyone"
ON blogs FOR SELECT
USING (true);

-- Authenticated users can manage content
CREATE POLICY "Authenticated users can insert projects"
ON projects FOR INSERT
TO authenticated
WITH CHECK (true);

CREATE POLICY "Authenticated users can update projects"
ON projects FOR UPDATE
TO authenticated
USING (true);

CREATE POLICY "Authenticated users can delete projects"
ON projects FOR DELETE
TO authenticated
USING (true);

CREATE POLICY "Authenticated users can insert blogs"
ON blogs FOR INSERT
TO authenticated
WITH CHECK (true);

CREATE POLICY "Authenticated users can update blogs"
ON blogs FOR UPDATE
TO authenticated
USING (true);

CREATE POLICY "Authenticated users can delete blogs"
ON blogs FOR DELETE
TO authenticated
USING (true);
```

#### 3. Set Up Storage Bucket

1. Go to **Storage** in Supabase Dashboard
2. Create a new bucket named `portfolio-images`
3. Set it to **Public** access
4. Configure upload policies for authenticated users

#### 4. Create Admin User

1. Go to **Authentication** > **Users**
2. Click **Add User** and create your admin account
3. Note the credentials for logging into the Flutter app

---

### Flutter Admin Panel

#### 1. Clone the Repository

```bash
git clone https://github.com/shahzad885/my-portfolio.git
cd my-portfolio/shahzad_portfolio
```

#### 2. Install Dependencies

```bash
flutter pub get
```

#### 3. Configure Supabase

Open `lib/main.dart` and update with your Supabase credentials:

```dart
await Supabase.initialize(
  url: 'YOUR_SUPABASE_PROJECT_URL',
  anonKey: 'YOUR_SUPABASE_ANON_KEY',
);
```

#### 4. Run the App

```bash
# Run on connected device/emulator
flutter run

# Build APK (Android)
flutter build apk --release

# Build IPA (iOS)
flutter build ios --release
```

#### 5. Login

Use the admin credentials created in Supabase Auth to log in to the app.

---

### Web Frontend

#### 1. Configure Supabase

Open `web_frontend/assets/js/script.js` and add your Supabase credentials:

```javascript
const SUPABASE_URL = 'YOUR_SUPABASE_PROJECT_URL';
const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
```

#### 2. Update Personal Information

Edit `web_frontend/index.html` to customize:
- Personal details (name, email, phone)
- About section
- Skills and services
- Resume (education, experience)
- Social media links

#### 3. Deploy

##### Option A: Local Testing
```bash
cd web_frontend
python -m http.server 8000
# Visit http://localhost:8000
```

##### Option B: Netlify
1. Drag the `web_frontend` folder to [Netlify Drop](https://app.netlify.com/drop)
2. Your site is live!

##### Option C: GitHub Pages
1. Push `web_frontend` to a GitHub repository
2. Enable GitHub Pages in repository settings
3. Select the main branch and `/web_frontend` folder

##### Option D: Vercel
```bash
cd web_frontend
vercel --prod
```

---

<<<<<<< HEAD
## 📸 Screenshots

### Flutter Admin Panel
| Home Dashboard | Projects Management | Blog Editor |
|----------------|---------------------|-------------|
| ![Home](screenshots/admin-home.png) | ![Projects](screenshots/admin-projects.png) | ![Blog](screenshots/admin-blog.png) |

### Web Frontend
| Hero Section | Portfolio | Contact |
|--------------|-----------|---------|
| ![Hero](screenshots/web-hero.png) | ![Portfolio](screenshots/web-portfolio.png) | ![Contact](screenshots/web-contact.png) |

---
=======
>>>>>>> 3d9c91afe3d9430aa72ea9f57d27bb13c0feacf4

## 🗄️ Database Schema

### `projects` Table
| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `title` | TEXT | Project name |
| `description` | TEXT | Project details |
| `image_url` | TEXT | Screenshot/preview image |
| `github_url` | TEXT | Repository link |
| `live_url` | TEXT | Deployed project URL |
| `technologies` | TEXT[] | Tech stack array |
| `created_at` | TIMESTAMP | Creation date |
| `updated_at` | TIMESTAMP | Last modified date |

### `blogs` Table
| Column | Type | Description |
|--------|------|-------------|
| `id` | UUID | Primary key |
| `title` | TEXT | Blog post title |
| `content` | TEXT | Full article content |
| `excerpt` | TEXT | Short summary |
| `image_url` | TEXT | Featured image |
| `author` | TEXT | Author name |
| `published` | BOOLEAN | Visibility status |
| `created_at` | TIMESTAMP | Creation date |
| `updated_at` | TIMESTAMP | Last modified date |

---

## 🔌 API Endpoints

All endpoints use Supabase's auto-generated REST API:

### Projects
```javascript
// Get all projects
GET /rest/v1/projects?select=*

// Get single project
GET /rest/v1/projects?id=eq.{uuid}&select=*

// Create project
POST /rest/v1/projects
Body: { title, description, image_url, ... }

// Update project
PATCH /rest/v1/projects?id=eq.{uuid}
Body: { title, description, ... }

// Delete project
DELETE /rest/v1/projects?id=eq.{uuid}
```

### Blogs
```javascript
// Get all blogs
GET /rest/v1/blogs?select=*&order=created_at.desc

// Get published blogs only
GET /rest/v1/blogs?select=*&published=eq.true

// Create blog
POST /rest/v1/blogs
Body: { title, content, excerpt, ... }

// Update blog
PATCH /rest/v1/blogs?id=eq.{uuid}
Body: { title, content, ... }

// Delete blog
DELETE /rest/v1/blogs?id=eq.{uuid}
```

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. **Fork the repository**
2. **Create a feature branch**: `git checkout -b feature/AmazingFeature`
3. **Commit your changes**: `git commit -m 'Add some AmazingFeature'`
4. **Push to the branch**: `git push origin feature/AmazingFeature`
5. **Open a Pull Request**

### Development Guidelines
- Follow Flutter/Dart style guide
- Write meaningful commit messages
- Test on both Android and iOS before submitting
- Update documentation for new features
- Keep dependencies up to date

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 📧 Contact

**Shahzad Ahmad**  
Software Developer & AI Specialist

- 📧 Email: [Shahzadktk885@gmail.com](mailto:Shahzadktk885@gmail.com)
- 🔗 LinkedIn: [linkedin.com/in/shahzad-ahmad-98b92b262](https://linkedin.com/in/shahzad-ahmad-98b92b262)
- 🐙 GitHub: [github.com/shahzad885](https://github.com/shahzad885)
<<<<<<< HEAD
- 🌐 Portfolio: [Your Portfolio URL]
=======
- 🌐 Portfolio: [https://my-portfolio-dun-nine-97.vercel.app/]
>>>>>>> 3d9c91afe3d9430aa72ea9f57d27bb13c0feacf4

---

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev) - UI framework
- [Supabase](https://supabase.com) - Backend infrastructure
- [Ionicons](https://ionic.io/ionicons) - Icon library
- [Google Fonts](https://fonts.google.com) - Typography
- Special thanks to the open-source community

---

<<<<<<< HEAD
## 🎓 Learn More

### Flutter Resources
- [Flutter Documentation](https://docs.flutter.dev/)
- [Flutter Cookbook](https://docs.flutter.dev/cookbook)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)

### Supabase Resources
- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Guide](https://supabase.com/docs/guides/getting-started/tutorials/with-flutter)
- [Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)

---
=======

>>>>>>> 3d9c91afe3d9430aa72ea9f57d27bb13c0feacf4

<div align="center">

### ⭐ Star this repository if you find it helpful!

Made with ❤️ by [Shahzad Ahmad](https://github.com/shahzad885)

</div> -->
