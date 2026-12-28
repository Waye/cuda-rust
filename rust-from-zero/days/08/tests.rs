use super::*;

#[test]
fn follows_the_whole_lifecycle() {
    let busy = step(State::Free, Event::Submit(7)).unwrap();
    assert_eq!(busy, State::InFlight(7));
    let ready = step(busy, Event::Finish(7)).unwrap();
    assert_eq!(ready, State::Ready(7));
    assert_eq!(step(ready, Event::Recycle), Ok(State::Free));
}

#[test]
fn cannot_reuse_a_busy_buffer() {
    let busy = State::InFlight(7);
    assert!(step(busy, Event::Recycle).is_err());
    assert!(step(busy, Event::Submit(8)).is_err());
}

#[test]
fn rejects_old_or_duplicate_notifications() {
    assert!(step(State::InFlight(8), Event::Finish(7)).is_err());
    assert!(step(State::Ready(7), Event::Finish(7)).is_err());
    assert!(step(State::Free, Event::Finish(7)).is_err());
}

#[test]
fn completed_data_is_not_free_until_recycled() {
    assert!(step(State::Ready(7), Event::Submit(8)).is_err());
    assert!(step(State::Free, Event::Recycle).is_err());
}
