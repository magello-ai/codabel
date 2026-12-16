require 'spec_helper'

describe Codabel::Record::Movement21 do
  subject {
    Codabel::Record::Movement21.for(data)
  }

  context 'with empty data' do
    let(:data) {
      { entry_date: Date.parse('2021-11-18') }
    }

    it 'generates a default record' do
      got = subject.to_coda
      expected = <<CODA.strip
2100010000                     0000000000000000000000000000000                                                     18112100000 0
CODA
      expect(got).to eql(expected)
    end
  end

  context 'with typical data' do
    let(:data) {
      {
        sequence_number: 17,
        detail_number: 3,
        bank_reference: 'foo bar',
        amount: -12_345,
        value_date: Date.parse('2021-11-17'),
        entry_date: Date.parse('2021-11-18'),
        communication: 'Hello world'
      }
    }

    it 'generates the expected record' do
      got = subject.to_coda
      expected = <<CODA.strip
2100170003foo bar              1000000000123450171121000000000Hello world                                          18112100000 0
CODA
      expect(got).to eql(expected)
    end
  end

  context 'with a structured communication' do
    let(:data) {
      {
        entry_date: Date.parse('2021-11-18'),
        communication: { structured: '121204102125' }
      }
    }

    it 'generates the expected record' do
      got = subject.to_coda
      expected = <<CODA.strip
2100010000                     0000000000000000000000000000001101121204102125                                      18112100000 0
CODA
      expect(got).to eql(expected)
    end
  end

  describe '#booking_level?' do
    it 'is true for detail number 0' do
      expect(described_class.for(detail_number: 0)).to be_booking_level
    end

    it 'is false for detail number greater than 0' do
      expect(described_class.for(detail_number: 1)).not_to be_booking_level
    end
  end
end

