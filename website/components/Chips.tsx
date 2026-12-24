const more = ['Lives on your desktop', 'Pin above other apps', 'Handwritten feel', 'No account', 'Data stays on your Mac', 'Open source (MIT)'];

export default function Chips() {
  return (
    <ul className="chips">{more.map((m) => <li key={m}>{m}</li>)}</ul>
  );
}
