from uv_python_smoke_test.calculator import add


def test_add_positive_integers() -> None:
    assert add(2, 3) == 5


def test_add_negative_integers() -> None:
    assert add(-2, -3) == -5


def test_add_with_zero() -> None:
    assert add(0, 7) == 7
