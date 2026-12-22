# frozen_string_literal: true

require 'spec_helper'

describe 'extlib::ip_to_cron' do
  it 'exists' do
    is_expected.not_to be_nil
  end

  describe 'when runinterval is 1 hour' do
    let(:runinterval) { 3600 }

    context 'and IP address is 10.0.0.150' do
      let(:facts) { { networking: { ip: '10.0.0.150' } } }

      it { is_expected.to run.with_params(runinterval).and_return(['*', [30]]) }
    end

    context 'and IP address is 10.0.0.160' do
      let(:facts) { { networking: { ip: '10.0.0.160' } } }

      it { is_expected.to run.with_params(runinterval).and_return(['*', [40]]) }
    end
  end

  context 'with IP address 10.0.0.1' do
    let(:facts) { { networking: { ip: '10.0.0.1' } } }

    describe 'when runinterval is 30 minutes' do
      let(:runinterval) { 1800 }

      it { is_expected.to run.with_params(runinterval).and_return(['*', [1, 31]]) }
    end

    describe 'when runinterval is 2 hours' do
      let(:runinterval) { 7200 }

      it { is_expected.to run.with_params(runinterval).and_return([[1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23], 1]) }
    end
  end

  describe 'when runinterval not specified and IP address is 10.0.0.60' do
    let(:facts) { { networking: { ip: '10.0.0.60' } } }

    it { is_expected.to run.and_return(['*', [0, 30]]) }
  end

  describe 'method parameter' do
    let(:facts) { { networking: { ip: '10.0.0.150' } } }

    it 'defaults to last_octet' do
      is_expected.to run.with_params(3600, 'last_octet').and_return(['*', [30]])
    end

    it 'rejects unknown methods' do
      is_expected.to run.with_params(3600, 'md5').and_raise_error(ArgumentError)
    end

    context 'with crc32' do
      it { is_expected.to run.with_params(3600, 'crc32').and_return(['*', [12]]) }
      it { is_expected.to run.with_params(1800, 'crc32').and_return(['*', [12, 42]]) }
      it { is_expected.to run.with_params(7200, 'crc32').and_return([[0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22], 12]) }
    end
  end
end
