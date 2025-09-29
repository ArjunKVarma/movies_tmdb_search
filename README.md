# TMDb Movie Search App

A Flutter app that searches for movies and TV shows using the TMDb API with a black-themed UI.

## Features

- 🔍 Real-time search using TMDb API
- 🎬 Displays movies and TV shows with posters
- ⭐ Shows ratings and release years
- 📱 Responsive grid layout
- 🎨 Dark theme with black background
- 🔄 Loading states and error handling


## Setup

1. Get your free TMDb API key from [https://www.themoviedb.org/settings/api](https://www.themoviedb.org/settings/api)

2. Replace `YOUR_TMDB_API_KEY` in `lib/services/movie_api_service.dart` with your actual API key:
   

3. Run the app:
   ```bash
   flutter run
   ```

## API Integration

The app uses the TMDb `/search/multi` endpoint:
- **Endpoint**: `https://api.themoviedb.org/3/search/multi`
- **Response**: Movies and TV shows with titles, posters, ratings, and release dates

The app uses the TMDb `/movie` endpoint:
- **Endpoint**: `https://api.themoviedb.org/3/movie/{?}`
- **Response**: Movie and TV shows details with titles, posters, ratings, and release dates etc...
## Dependencies

- `dio`: HTTP client for API calls
- `cached_network_image`: Efficient image loading and caching
- `url_launcher`: to parse and redirect to urls
- `flutter_bloc`: for state managment using provider and cubit

## Usage

1. Type in the search bar to search for movies or TV shows
2. Results appear in a responsive grid layout
3. Each card shows the poster, title, rating, and release year
4. Tap on results to view more details



