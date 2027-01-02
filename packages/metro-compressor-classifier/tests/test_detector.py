from metro_compressor_classifier import detect_anomaly


def test_result_is_unknown_without_a_model():
    assert detect_anomaly([{"timestamp": "2027-01-02T10:00:00+00:00", "sensors": {}}]) is None
