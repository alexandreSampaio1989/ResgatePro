require 'rails_helper'
require 'debug'

RSpec.describe Cargo, type: :model do
  let(:cargo) { create(:cargo) }

  describe "validações" do
    it "deve ser válido com atributos válidos" do
        expect(cargo).to be_valid
    end

    it "não deve ser válido sem nm_cargo" do
        _cargo = build(:cargo, nm_cargo: nil)
        expect(_cargo).not_to be_valid
        expect(_cargo.errors[:nm_cargo]).to include("Nome do cargo é obrigatório")
    end

    it "não deve ser válido com nm_cargo duplicado" do
        cargo2 = build(:cargo, nm_cargo: cargo.nm_cargo)
        expect(cargo2).not_to be_valid
        expect { cargo2.save! }.to raise_error(ActiveRecord::RecordInvalid, /Nome do cargo já está em uso./)
    end
  end

  describe "#enum tipo_cargo" do
    it "deve ter os tipos de cargo corretos" do
        expect(Cargo.tipo_cargos.keys).to match_array(%w[administrativo medico enfermeiro condutor condutor_socorrista brigadista bombeiro_civil marinheiro tecnico_enfermagem])
    end

    it "deve ter administrativo como valor padrão" do
        new_cargo = Cargo.new(nm_cargo: "Novo Cargo")
        expect(new_cargo.tipo_cargo).to eq("administrativo")
    end

    it "Não deve permitir criar um tipo de cargo inválido" do
        cargo = Cargo.new(nm_cargo: "Novo Cargo", tipo_cargo: "tipo_invalido")
        expect { cargo.save! }.to raise_error(ActiveRecord::RecordInvalid, /Tipo de cargo não é válido ou não está disponível./)
    end
  end

end