/// 一个缓冲区。括号中的编号属于任务，练习约定每次提交使用新编号。
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
enum State {
    Free,
    InFlight(u32),
    Ready(u32),
}

#[derive(Debug, Clone, Copy)]
enum Event {
    Submit(u32),
    Finish(u32),
    Recycle,
}

fn step(state: State, event: Event) -> Result<State, &'static str> {
    match (state, event) {
        (State::Free, Event::Submit(id)) => Ok(State::InFlight(id)),
        // TODO: 现在任意完成通知都会被接受。只允许匹配当前任务的通知。
        (State::InFlight(_), Event::Finish(done)) => Ok(State::Ready(done)),
        (State::Ready(_), Event::Recycle) => Ok(State::Free),
        _ => Err("此时不能执行该操作"),
    }
}

fn main() {
    let mut state = State::Free;
    let events = [
        Event::Submit(7),
        Event::Recycle,
        Event::Finish(6),
        Event::Finish(7),
        Event::Recycle,
        Event::Submit(8),
    ];

    for event in events {
        match step(state, event) {
            Ok(next) => {
                println!("{event:?} -> {next:?}");
                state = next;
            }
            Err(reason) => println!("{event:?} -> {reason}，仍为 {state:?}"),
        }
    }
}

#[cfg(test)]
mod tests;
