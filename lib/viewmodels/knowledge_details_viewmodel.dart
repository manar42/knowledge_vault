import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../models/knowledge.dart';
import '../services/database_service.dart';

/// Knowledge Details State
abstract class KnowledgeDetailsState extends Equatable {
  @override
  List<Object?> get props => [];
}

class KnowledgeDetailsInitial extends KnowledgeDetailsState {}

class KnowledgeDetailsLoading extends KnowledgeDetailsState {}

class KnowledgeDetailsLoaded extends KnowledgeDetailsState {
  final Knowledge knowledge;
  final List<Knowledge> relatedKnowledge;

  KnowledgeDetailsLoaded({
    required this.knowledge,
    required this.relatedKnowledge,
  });

  @override
  List<Object?> get props => [knowledge, relatedKnowledge];
}

class KnowledgeDetailsError extends KnowledgeDetailsState {
  final String message;

  KnowledgeDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Knowledge Details ViewModel
class KnowledgeDetailsViewModel extends Cubit<KnowledgeDetailsState> {
  KnowledgeDetailsViewModel() : super(KnowledgeDetailsInitial());

  /// تحميل تفاصيل المعرفة
  void loadKnowledgeDetails(String id) {
    try {
      emit(KnowledgeDetailsLoading());

      final knowledge = DatabaseService.getKnowledgeById(id);
      if (knowledge == null) {
        emit(KnowledgeDetailsError('Knowledge not found'));
        return;
      }

      final relatedKnowledge = DatabaseService.getRelatedKnowledge(id);

      emit(KnowledgeDetailsLoaded(
        knowledge: knowledge,
        relatedKnowledge: relatedKnowledge,
      ));
    } catch (e) {
      emit(KnowledgeDetailsError('Error loading knowledge: $e'));
    }
  }

  /// حذف المعرفة
  Future<bool> deleteKnowledge(String id) async {
    try {
      await DatabaseService.deleteKnowledge(id);
      return true;
    } catch (e) {
      emit(KnowledgeDetailsError('Error deleting knowledge: $e'));
      return false;
    }
  }
}
