class EquipeMembro < ApplicationRecord
    self.table_name = "tb_equipe_membros"

    belongs_to :equipe, class_name: "Equipe", foreign_key: "equipe_id"
    belongs_to :funcionario, class_name: "Funcionario", foreign_key: "funcionario_id"

    MAX_MEMBROS = 3

    validates :equipe_id, :funcionario_id, presence: true
    validates :funcionario_id, uniqueness: { scope: :equipe_id, message: "já faz parte desta equipe" }

    validate :valida_limite_de_membros, on: :create

    private
        def valida_limite_de_membros
            return unless equipe
            if equipe.equipe_membros.count >= MAX_MEMBROS
                errors.add(:equipe_id, "A equipe não pode ter mais de #{MAX_MEMBROS} membros.")
            end
        end
end