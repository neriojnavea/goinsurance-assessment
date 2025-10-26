require 'rails_helper'

RSpec.describe Import do
  before(:all) do
    ActiveRecord::Migration.create_table :test_configs, force: true do |t|
      t.integer :age
      t.decimal :multiplier, precision: 10, scale: 4
      t.timestamps
    end

    class TestConfig < ApplicationRecord
      validates :age, presence: true
      validates :multiplier, presence: true
    end
  end

  after(:all) do
    ActiveRecord::Migration.drop_table :test_configs
    Object.send(:remove_const, :TestConfig)
  end

  let(:valid_csv_content) do
    <<~CSV
      age;multiplier
      25;1,7500
      30;1,5000
      35;1,2500
    CSV
  end

  let(:invalid_csv_content) do
    <<~CSV
      age;multiplier
      ;1,7500
      30;
    CSV
  end

  let(:temp_csv_file) do
    file = Tempfile.new([ 'test', '.csv' ])
    file.write(valid_csv_content)
    file.rewind
    file
  end

  let(:invalid_temp_csv_file) do
    file = Tempfile.new([ 'test_invalid', '.csv' ])
    file.write(invalid_csv_content)
    file.rewind
    file
  end

  after do
    temp_csv_file.close
    temp_csv_file.unlink
    invalid_temp_csv_file.close
    invalid_temp_csv_file.unlink
  end

  describe '.csv' do
    context 'with valid CSV file' do
      it 'imports all records successfully' do
        result = described_class.csv(temp_csv_file.path, TestConfig)

        puts "Result: #{result.inspect}" if !result[:success]
        expect(result[:success]).to be true
        expect(result[:message]).to eq('Imported 3 records')
        expect(TestConfig.count).to eq(3)
      end

      it 'converts European decimals to Ruby format' do
        described_class.csv(temp_csv_file.path, TestConfig)

        record = TestConfig.find_by(age: 25)
        expect(record.multiplier).to eq(BigDecimal('1.7500'))

        record = TestConfig.find_by(age: 30)
        expect(record.multiplier).to eq(BigDecimal('1.5000'))
      end

      it 'returns success status with record count' do
        result = described_class.csv(temp_csv_file.path, TestConfig)

        expect(result).to be_a(Hash)
        expect(result[:success]).to be true
        expect(result[:message]).to include('Imported')
        expect(result[:message]).to include('3 records')
      end

      it 'clears existing data before import' do
        TestConfig.create!(age: 99, multiplier: 9.9999)
        expect(TestConfig.count).to eq(1)

        described_class.csv(temp_csv_file.path, TestConfig)
        expect(TestConfig.find_by(age: 99)).to be_nil
        expect(TestConfig.count).to eq(3)
      end
    end

    context 'with invalid CSV file' do
      it 'returns error for missing file' do
        result = described_class.csv('/nonexistent/file.csv', TestConfig)

        expect(result[:success]).to be false
        expect(result[:message]).to include('File not found')
        expect(result[:message]).to include('/nonexistent/file.csv')
      end

      it 'returns error for invalid data' do
        result = described_class.csv(invalid_temp_csv_file.path, TestConfig)

        expect(result[:success]).to be false
        expect(result[:message]).to include('Error')
      end
    end

    context 'with transaction rollback' do
      it 'rolls back on validation error' do
        csv_content = <<~CSV
          age;multiplier
          25;1,7500
          ;1,5000
        CSV

        file = Tempfile.new([ 'rollback_test', '.csv' ])
        file.write(csv_content)
        file.rewind

        result = described_class.csv(file.path, TestConfig)

        expect(result[:success]).to be false
        expect(TestConfig.count).to eq(0)

        file.close
        file.unlink
      end

      it 'does not create partial imports' do
        initial_count = TestConfig.count

        csv_content = <<~CSV
          age;multiplier
          25;1,7500
          ;
          35;1,2500
        CSV

        file = Tempfile.new([ 'partial_test', '.csv' ])
        file.write(csv_content)
        file.rewind

        described_class.csv(file.path, TestConfig)

        expect(TestConfig.count).to eq(initial_count)

        file.close
        file.unlink
      end
    end

    context 'with decimal conversion edge cases' do
      it 'handles integers without conversion' do
        csv_content = <<~CSV
          age;multiplier
          25;1,7500
        CSV

        file = Tempfile.new([ 'integer_test', '.csv' ])
        file.write(csv_content)
        file.rewind

        described_class.csv(file.path, TestConfig)

        record = TestConfig.find_by(age: 25)
        expect(record.age).to eq(25)

        file.close
        file.unlink
      end

      it 'handles multiple decimal formats' do
        csv_content = <<~CSV
          age;multiplier
          25;1,7500
          30;2,0000
          35;0,9000
        CSV

        file = Tempfile.new([ 'decimal_formats_test', '.csv' ])
        file.write(csv_content)
        file.rewind

        described_class.csv(file.path, TestConfig)

        expect(TestConfig.find_by(age: 25).multiplier).to eq(BigDecimal('1.7500'))
        expect(TestConfig.find_by(age: 30).multiplier).to eq(BigDecimal('2.0000'))
        expect(TestConfig.find_by(age: 35).multiplier).to eq(BigDecimal('0.9000'))

        file.close
        file.unlink
      end
    end
  end
end
