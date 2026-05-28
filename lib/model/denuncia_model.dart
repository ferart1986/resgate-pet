class DenunciaModel {
  final int? id;
  final String nome;
  final String endereco;
  final String telefone;
  final String denuncia;
  final String fotoPath; // Armazenaremos o caminho da foto

  DenunciaModel({
    this.id,
    required this.nome,
    required this.endereco,
    required this.telefone,
    required this.denuncia,
    required this.fotoPath,
  });

  // Converte o Objeto em um Map para salvar no SQLite
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'endereco': endereco,
      'telefone': telefone,
      'denuncia': denuncia,
      'fotoPath': fotoPath,
    };
  }

  // Converte um Map do SQLite de volta para o Objeto DenunciaModel
  factory DenunciaModel.fromMap(Map<String, dynamic> map) {
    return DenunciaModel(
      id: map['id'],
      nome: map['nome'],
      endereco: map['endereco'],
      telefone: map['telefone'],
      denuncia: map['denuncia'],
      fotoPath: map['fotoPath'],
    );
  }
}