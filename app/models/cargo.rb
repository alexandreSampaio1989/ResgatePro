class Cargo < ApplicationRecord
    self.table_name = "tb_cargos"

    has_many :funcionario_cargos, class_name: "FuncionarioCargo", dependent: :destroy
    has_many :funcionarios, through: :funcionario_cargos, source: :funcionario

    validates :nm_cargo, presence: { message: "Nome do cargo é obrigatório" }, uniqueness: {message: "Nome do cargo já está em uso."}
    validates :tipo_cargo, presence: { message: "Tipo de cargo é obrigatório" }

    enum :tipo_cargo, {
        administrativo: "administrativo",
        medico: "medico",
        enfermeiro: "enfermeiro",
        condutor: "condutor",
        condutor_socorrista: "condutor_socorrista",
        brigadista: "brigadista",
        bombeiro_civil: "bombeiro_civil",
        marinheiro: "marinheiro",
        tecnico_enfermagem: "tecnico_enfermagem"
    }, default: :administrativo, validate: { message: "Tipo de cargo não é válido ou não está disponível." }
end