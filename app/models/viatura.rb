class Viatura < ApplicationRecord
    self.table_name = "tb_viaturas"

    has_many :equipes, foreign_key: "viatura_id", dependent: :nullify

    validates :numero, :placa, :descricao_viatura, :tipo_viatura, presence: true
    validates :placa, uniqueness: true

    enum :status, { disponivel: 0, indisponivel: 1, em_manutencao: 2 }, default: :disponivel
    
    def disponivel?
        status == "disponivel"
    end

    def indisponivel?
        status == "indisponivel"
    end

    def em_manutencao?
        status == "em_manutencao"
    end
end