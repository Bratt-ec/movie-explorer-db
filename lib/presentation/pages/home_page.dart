import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:moviedb_app/core/constants/app_routes.dart';
import '../bloc/movies/movies_bloc.dart';
import '../bloc/movies/movies_event.dart';
import '../bloc/movies/movies_state.dart';
import '../widgets/animated_widgets.dart';
import '../../core/l10n/app_localizations.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scrollController = ScrollController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    context.read<MoviesBloc>().add(FetchMovies());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) context.read<MoviesBloc>().add(FetchMovies());
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appTitle')),
        actions: [
           IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => context.go(AppRoutes.favorites),
            tooltip: context.tr('favorites'),
            color: Colors.red,
          ),
           IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => context.go(AppRoutes.settings),
            tooltip: context.tr('settings'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: SearchBar(
              controller: _searchController,
              hintText: context.tr('searchHint'),
              onChanged: (query) => {
                if(query.isEmpty) {
                  context.read<MoviesBloc>().add(FetchMovies())
                } else {
                  context.read<MoviesBloc>().add(SearchMovies(query))
                }
              },
              leading: const Icon(Icons.search),
            ),
          ),
        ),
      ),
      body: BlocBuilder<MoviesBloc, MoviesState>(
        builder: (context, state) {
          if (state.status == MoviesStatus.loading && state.movies.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == MoviesStatus.failure && state.movies.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(context.tr('error')),
                  TextButton(
                    onPressed: () => context.read<MoviesBloc>().add(FetchMovies()),
                    child: Text(context.tr('retry')),
                  )
                ],
              )
            );
          }
          if (state.movies.isEmpty) {
            return Center(child: Text(context.tr('noMovies')));
          }

          return ListView.builder(
            controller: _scrollController,
            itemCount: state.hasReachedMax ? state.movies.length : state.movies.length + 1,
            itemBuilder: (context, index) {
              if (index >= state.movies.length) {
                return const Center(child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ));
              }
              final movie = state.movies[index];
              return MovieCard(
                movie: movie,
                onTap: () => context.push(AppRoutes.detail, extra: movie),
              );
            },
          );
        },
      ),
    );
  }
}