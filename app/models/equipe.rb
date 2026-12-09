class Equipe < ApplicationRecord
    self.table_name = "tb_equipes"

    TIPOS_CARGO_OPERACIONAL = %w[
        medico
        enfermeiro
        condutor
        condutor_socorrista
        tecnico_enfermagem
    ].freeze

    belongs_to :empresa, optional: true
    belongs_to :viatura, optional: true

    # Relação limpa de muitos para muitos com os funcionários
    has_many :equipe_membros, class_name: "EquipeMembro", foreign_key: "equipe_id", dependent: :destroy
    has_many :funcionarios, through: :equipe_membros, source: :funcionario

    validates :nm_equipe, presence: { message: "não pode ficar em branco" } 
    validates :nm_equipe, uniqueness: { scope: :empresa_id, message: "já existe"}
    validates :viatura_id, uniqueness: { message: "já está associada a outra equipe" }

    # Escopos úteis para o dia a dia da operação
    scope :em_operacao, -> { where(fora_de_operacao: false) }

    validate :validar_operacao_ativa, if: :entrando_em_operacao?

    def em_operacao?
        !fora_de_operacao
    end

    def pronto_para_operacao?
        membros_ativos = funcionarios.where(status: true)

        return false if membros_ativos.empty?
        return false if membros_ativos.count > EquipeMembro::MAX_MEMBROS
        return false if viatura.nil?
        return false if viatura.em_manutencao? || viatura.indisponivel?

        #binding.break
        membros_ativos.all? { |func| func.cargos.where(tipo_cargo: TIPOS_CARGO_OPERACIONAL).exists? }
    end

    def colocar_em_operacao
        if pronto_para_operacao?
            update(fora_de_operacao: false)
        else
            errors.add(:base, "A equipe não está pronta para entrar em operação.")
            false
        end
    end

    private
        def entrando_em_operacao?
           !fora_de_operacao && (fora_de_operacao_changed? || persisted?)
        end

        def validar_operacao_ativa
            unless pronto_para_operacao?
                errors.add(:base, "A equipe não pode estar em operação sem os colaboradores ativos.")
            end
        end
end