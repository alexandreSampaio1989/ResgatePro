class Funcionario < ApplicationRecord
    self.table_name = "tb_funcionarios"

    belongs_to :empresa, foreign_key: "empresa_id"
    has_one :cnh, foreign_key: "funcionario_id", dependent: :destroy

    # Relação de muitos para muitos via tabela intermediária
    has_many :funcionario_cargos, class_name: "FuncionarioCargo", foreign_key: "funcionario_id", dependent: :destroy
    has_many :cargos, 
        through: :funcionario_cargos, 
        source: :cargo, 
        before_add: [
            :verificar_cargo_duplicado, 
            :validar_limite_de_cargos
        ]
    
    validates :nm_funcionario, :cpf, presence: true
    validates :cpf, uniqueness: true

    has_one_attached :foto

    delegate :vencida?, to: :cnh, prefix: true, allow_nil: true

    def precisa_de_cnh?
        #binding.break
        cargos.where(tipo_cargo: ["condutor", "condutor_socorrista", "marinheiro"]).exists?
    end

    private
        def verificar_cargo_duplicado(_cargo)
            if cargos.include?(_cargo)
                errors.add(:cargos, "Cargo já está associado ao colaborador.")
                raise ActiveRecord::RecordInvalid.new(self)
            end
        end

        def validar_limite_de_cargos(_cargo)
            if funcionario_cargos.count >= 2
                errors.add(:cargos, "Não é permitido ter mais de dois cargos.")
                raise ActiveRecord::RecordInvalid.new(self)
            end
        end
end