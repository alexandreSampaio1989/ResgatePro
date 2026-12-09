require 'rails_helper'
require 'debug'

RSpec.describe Equipe, type: :model do
  let(:empresa) { create(:empresa) }
  let(:equipe)  { create(:equipe, empresa: empresa, fora_de_operacao: true) }
  let(:medico)     { create(:funcionario, empresa: empresa, tipo_cargo: :medico) }
  let(:enfermeiro) { create(:funcionario, empresa: empresa, tipo_cargo: :enfermeiro) }
  let(:condutor)   { create(:funcionario, empresa: empresa, tipo_cargo: :condutor) }
  let(:condutor_socorrista) { create(:funcionario, empresa: empresa, tipo_cargo: :condutor_socorrista) }
  let(:tecnico_enfermagem) { create(:funcionario, empresa: empresa, tipo_cargo: :tecnico_enfermagem) }

  describe "#limite de colaboradores" do
    it "não deve permitir mais de 3 colaboradores" do
      equipe.funcionarios << [medico, enfermeiro, condutor]
     
      expect(equipe.funcionarios.count).to eq(3)

      # Tentar adicionar um quarto colaborador
      expect {
        equipe.funcionarios << tecnico_enfermagem
      }.to raise_error(ActiveRecord::RecordInvalid, /A equipe não pode ter mais de 3 membros./)
    end
  end

  describe "#pronto_para_operacao?" do
    it "Deve pronta para operação se a equipe tiver 3 colaboradores" do
      equipe.funcionarios << [medico, enfermeiro, condutor]

      expect(equipe.funcionarios.count).to eq(3)
      expect(equipe.pronto_para_operacao?).to be true
    end

    it "Não deve estar pronta pra operação se não tiver viatura" do
      empresa = create(:empresa)
      equipe = create(:equipe, empresa: empresa, viatura: nil, fora_de_operacao: true)

      medico   = create(:funcionario, empresa: empresa, tipo_cargo: :medico)
      condutor = create(:funcionario, empresa: empresa, tipo_cargo: :condutor)
      equipe.funcionarios << [medico, condutor]

      # Com fora_de_operacao: true, o registro em si é válido (pode ficar em montagem/aguardando viatura):
      expect(equipe).to be_valid
      expect(equipe.pronto_para_operacao?).to be false
      
      equipe.fora_de_operacao = false
      expect(equipe).not_to be_valid
      expect(equipe.errors[:base]).to be_present
    end

    it "Não deve estar pronta pra operação se viatura selecionada estiver indisponível/em_manutencao" do
      equipe.viatura = create(:viatura, status: :em_manutencao)
      equipe.funcionarios << [medico, enfermeiro, condutor]
      equipe.fora_de_operacao = true

      expect(equipe.pronto_para_operacao?).to be false
    end
  end

  describe "#em_operacao?" do
    it "Está em operação se tiver viatura disponível e os colaboradores permitidos" do
      equipe.funcionarios << [medico, enfermeiro, condutor]
      equipe.viatura = create(:viatura)
      equipe.fora_de_operacao = false

      expect(equipe.pronto_para_operacao?).to be true
      expect(equipe.em_operacao?).to be true
    end
  end
end