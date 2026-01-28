import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:tadween/core/util/network/api_base_helper.dart';
import 'package:tadween/core/util/network/data_source_result.dart';
import 'package:tadween/features/document/data/params/all_folder_params.dart';
import 'package:tadween/features/document/data/params/create_folder_params.dart';
import 'package:tadween/features/document/data/params/merge_chunks_params.dart';
import 'package:tadween/features/document/data/params/read_document_file_params.dart';
import 'package:tadween/features/document/data/params/show_folder_params.dart';
import 'package:tadween/features/document/data/params/upload_file_chunk_params.dart';
import 'package:tadween/features/document/data/params/move_file_params.dart';
import 'package:tadween/features/document/data/params/move_folder_params.dart';
import 'package:tadween/features/document/data/params/show_folder_files.dart';
import 'package:tadween/features/document/data/params/update_file_params.dart';
import 'package:tadween/features/document/data/params/update_folder_params.dart';

abstract class DocumentRemoteDataSource {
  //Folders
  DatasourceResult getAllFolders(AllFolderParams params);
  DatasourceResult showFolders(ShowFolderParams params);
  DatasourceResult createFolders(CreateFolderParams params);
  DatasourceResult updateFolder(UpdateFolderParams params);
  DatasourceResult deleteFolder(int id);
  DatasourceResult moveFolder(MoveFolderParams params);

  //Files
  DatasourceResult showFolderFiles(ShowFolderFiles params);
  DatasourceResult updateFile(UpdateFileParams params);
  DatasourceResult moveFile(MoveFileParams params);
  DatasourceResult deleteFile(int id);
  Future<Response<ResponseBody>> readFile(ReadDocumentFileParams params);

  //Upload File chunk
  DatasourceResult uploadFileChunk(UploadFileChunkParams params);
  DatasourceResult mergeChunks(MergeChunksParams params);
}

@LazySingleton(as: DocumentRemoteDataSource)
class DocumentRemoteDataSourceImpl implements DocumentRemoteDataSource {
  final ApiBaseHelper apiBaseHelper;

  DocumentRemoteDataSourceImpl(this.apiBaseHelper);

  @override
  DatasourceResult getAllFolders(AllFolderParams params) async {
    return await apiBaseHelper.get(
      url: 'folder',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult showFolders(ShowFolderParams params) async {
    return await apiBaseHelper.get(
      url: 'folder/${params.contractId}',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult createFolders(CreateFolderParams params) async {
    return await apiBaseHelper.post(url: 'folder', body: params.toQuery());
  }

  @override
  DatasourceResult deleteFolder(int id) async {
    return await apiBaseHelper.delete(url: 'folder/$id');
  }

  @override
  DatasourceResult moveFolder(MoveFolderParams params) async {
    return await apiBaseHelper.patch(url: 'folder', body: params.toQuery());
  }

  @override
  DatasourceResult updateFolder(UpdateFolderParams params) async {
    return await apiBaseHelper.put(
      url: 'folder/${params.id}',
      body: params.toQuery(),
    );
  }

  @override
  DatasourceResult showFolderFiles(ShowFolderFiles params) async {
    return await apiBaseHelper.get(
      url: 'folder/file/${params.id}',
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult updateFile(UpdateFileParams params) async {
    return await apiBaseHelper.put(
      url: 'folder/file/${params.id}',
      body: params.toQuery(),
    );
  }

  @override
  DatasourceResult deleteFile(int id) async {
    return await apiBaseHelper.delete(url: 'folder/file/$id');
  }

  @override
  DatasourceResult moveFile(MoveFileParams params) async {
    return await apiBaseHelper.patch(
      url: 'folder/file',
      body: params.toQuery(),
    );
  }

  @override
  DatasourceResult uploadFileChunk(UploadFileChunkParams params) async {
    return await apiBaseHelper.post(
      url: 'file/upload-chunk',
      body: params.toBody(),
      queryParameters: params.toQuery(),
    );
  }

  @override
  DatasourceResult mergeChunks(MergeChunksParams params) async {
    return await apiBaseHelper.post(url: 'folder/file', body: params.toBody());
  }

  @override
  Future<Response<ResponseBody>> readFile(ReadDocumentFileParams params) async {
    return await apiBaseHelper.getBinaryStream(
      url: 'folder/file/${params.fileId}',
      queryParameters: params.toParams,
    );
  }
}
