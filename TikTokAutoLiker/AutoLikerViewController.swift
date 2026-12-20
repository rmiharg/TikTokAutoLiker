import UIKit
import WebKit

class AutoLikerViewController: UIViewController {

    // MARK: - UI

    private let webView = WKWebView()
    private let toolbar = UIView()
    private let toggleButton = UIButton(type: .system)
    private let speedSlider = UISlider()
    private let speedLabel = UILabel()
    private let statusLabel = UILabel()
    private let urlField = UITextField()
    private let goButton = UIButton(type: .system)

    private var isLiking = false
    private var likeTimer: Timer?
    private var likeInterval: TimeInterval = 0.3  // seconds between likes

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "TT Auto Liker"
        view.backgroundColor = .black
        navigationController?.navigationBar.barStyle = .black
        navigationController?.navigationBar.tintColor = .systemPink
        navigationController?.navigationBar.titleTextAttributes = [.foregroundColor: UIColor.white]

        setupUI()
        loadTikTokLive()
    }

    // MARK: - Setup

    private func setupUI() {
        // --- URL bar ---
        let urlBar = UIView()
        urlBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(urlBar)

        urlField.translatesAutoresizingMaskIntoConstraints = false
        urlField.placeholder = "tiktok.com/@username/live"
        urlField.font = .systemFont(ofSize: 14)
        urlField.borderStyle = .roundedRect
        urlField.autocapitalizationType = .none
        urlField.autocorrectionType = .no
        urlField.keyboardType = .URL
        urlField.returnKeyType = .go
        urlField.delegate = self
        urlField.backgroundColor = UIColor(white: 0.15, alpha: 1)
        urlField.textColor = .white
        urlBar.addSubview(urlField)

        goButton.translatesAutoresizingMaskIntoConstraints = false
        goButton.setTitle("Go", for: .normal)
        goButton.titleLabel?.font = .boldSystemFont(ofSize: 14)
        goButton.addTarget(self, action: #selector(goTapped), for: .touchUpInside)
        urlBar.addSubview(goButton)

        // --- WebView ---
        webView.translatesAutoresizingMaskIntoConstraints = false
        webView.navigationDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.scrollView.contentInsetAdjustmentBehavior = .never
        // mobile user agent so TikTok serves the mobile live page
        webView.customUserAgent = "Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1"
        view.addSubview(webView)

        // --- Bottom toolbar ---
        toolbar.translatesAutoresizingMaskIntoConstraints = false
        toolbar.backgroundColor = UIColor(white: 0.1, alpha: 0.95)
        view.addSubview(toolbar)

        // toggle
        toggleButton.translatesAutoresizingMaskIntoConstraints = false
        toggleButton.setTitle("▶  START", for: .normal)
        toggleButton.titleLabel?.font = .boldSystemFont(ofSize: 18)
        toggleButton.tintColor = .systemGreen
        toggleButton.addTarget(self, action: #selector(toggleLiking), for: .touchUpInside)
        toolbar.addSubview(toggleButton)

        // speed
        speedLabel.translatesAutoresizingMaskIntoConstraints = false
        speedLabel.text = "Speed: 3.3/s"
        speedLabel.font = .monospacedSystemFont(ofSize: 12, weight: .medium)
        speedLabel.textColor = .lightGray
        toolbar.addSubview(speedLabel)

        speedSlider.translatesAutoresizingMaskIntoConstraints = false
        speedSlider.minimumValue = 0.05
        speedSlider.maximumValue = 1.0
        speedSlider.value = Float(likeInterval)
        speedSlider.minimumTrackTintColor = .systemPink
        speedSlider.addTarget(self, action: #selector(speedChanged), for: .valueChanged)
        toolbar.addSubview(speedSlider)

        // status
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.text = "idle"
        statusLabel.font = .monospacedSystemFont(ofSize: 11, weight: .regular)
        statusLabel.textColor = .gray
        statusLabel.textAlignment = .center
        toolbar.addSubview(statusLabel)

        // --- Layout ---
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            urlBar.topAnchor.constraint(equalTo: safe.topAnchor),
            urlBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 8),
            urlBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -8),
            urlBar.heightAnchor.constraint(equalToConstant: 40),

            urlField.leadingAnchor.constraint(equalTo: urlBar.leadingAnchor),
            urlField.centerYAnchor.constraint(equalTo: urlBar.centerYAnchor),
            urlField.trailingAnchor.constraint(equalTo: goButton.leadingAnchor, constant: -6),
            urlField.heightAnchor.constraint(equalToConstant: 32),

            goButton.trailingAnchor.constraint(equalTo: urlBar.trailingAnchor),
            goButton.centerYAnchor.constraint(equalTo: urlBar.centerYAnchor),
            goButton.widthAnchor.constraint(equalToConstant: 36),

            webView.topAnchor.constraint(equalTo: urlBar.bottomAnchor, constant: 4),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: toolbar.topAnchor),

            toolbar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            toolbar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            toolbar.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            toolbar.heightAnchor.constraint(equalToConstant: 110),

            toggleButton.topAnchor.constraint(equalTo: toolbar.topAnchor, constant: 8),
            toggleButton.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),

            speedLabel.topAnchor.constraint(equalTo: toggleButton.bottomAnchor, constant: 10),
            speedLabel.leadingAnchor.constraint(equalTo: toolbar.leadingAnchor, constant: 16),

            speedSlider.centerYAnchor.constraint(equalTo: speedLabel.centerYAnchor),
            speedSlider.leadingAnchor.constraint(equalTo: speedLabel.trailingAnchor, constant: 8),
            speedSlider.trailingAnchor.constraint(equalTo: toolbar.trailingAnchor, constant: -16),

            statusLabel.topAnchor.constraint(equalTo: speedSlider.bottomAnchor, constant: 6),
            statusLabel.centerXAnchor.constraint(equalTo: toolbar.centerXAnchor),
        ])
    }

    private func loadTikTokLive() {
        if let url = URL(string: "https://www.tiktok.com/live") {
            webView.load(URLRequest(url: url))
        }
    }

    // MARK: - Actions

    @objc private func goTapped() {
        navigateToURL()
    }

    private func navigateToURL() {
        urlField.resignFirstResponder()
        guard var text = urlField.text, !text.isEmpty else { return }
        if !text.hasPrefix("http") {
            text = "https://www.tiktok.com/@\(text)/live"
        }
        if let url = URL(string: text) {
            webView.load(URLRequest(url: url))
        }
    }

    @objc private func toggleLiking() {
        isLiking.toggle()
        if isLiking {
            toggleButton.setTitle("⏸  STOP", for: .normal)
            toggleButton.tintColor = .systemRed
            statusLabel.text = "sending likes..."
            statusLabel.textColor = .systemPink
            startLiking()
        } else {
            toggleButton.setTitle("▶  START", for: .normal)
            toggleButton.tintColor = .systemGreen
            statusLabel.text = "idle"
            statusLabel.textColor = .gray
            stopLiking()
        }
    }

    @objc private func speedChanged() {
        likeInterval = TimeInterval(speedSlider.value)
        let perSec = 1.0 / likeInterval
        speedLabel.text = String(format: "Speed: %.1f/s", perSec)
        if isLiking {
            stopLiking()
            startLiking()
        }
    }

    // MARK: - Like injection

    private func startLiking() {
        likeTimer = Timer.scheduledTimer(withTimeInterval: likeInterval, repeats: true) { [weak self] _ in
            self?.sendLike()
        }
    }

    private func stopLiking() {
        likeTimer?.invalidate()
        likeTimer = nil
    }

    private func sendLike() {
        // Strategy: find the like/heart button area in the TikTok Live DOM and
        // dispatch synthetic pointer events on it. TikTok's live page renders a
        // tap-to-like zone — we target it by multiple selectors to handle layout
        // changes across versions.
        let js = """
        (function() {
            // Multiple selector strategies for the like area
            var selectors = [
                '[class*="like" i][class*="btn" i]',
                '[class*="like" i][class*="button" i]',
                '[class*="heart" i]',
                '[data-e2e="like-icon"]',
                '[class*="DuxLikeButton"]',
                '[class*="likeWrapper"]',
                '[class*="like-btn"]',
                'button[class*="like"]',
                // fallback: bottom-right quadrant tap (where the like zone lives)
            ];

            var el = null;
            for (var i = 0; i < selectors.length; i++) {
                el = document.querySelector(selectors[i]);
                if (el) break;
            }

            if (el) {
                var rect = el.getBoundingClientRect();
                var x = rect.left + rect.width / 2;
                var y = rect.top + rect.height / 2;
                ['pointerdown', 'pointerup', 'click'].forEach(function(type) {
                    el.dispatchEvent(new PointerEvent(type, {
                        bubbles: true, cancelable: true, view: window,
                        clientX: x, clientY: y,
                        pointerId: 1, pointerType: 'touch'
                    }));
                });
                return 'hit:' + selectors.indexOf(selectors[0]);
            }

            // Fallback: dispatch touch in the bottom-right area where the like zone is
            var vw = window.innerWidth;
            var vh = window.innerHeight;
            var tx = vw * 0.85;
            var ty = vh * 0.65;
            var target = document.elementFromPoint(tx, ty);
            if (target) {
                var touch = new Touch({
                    identifier: Date.now(),
                    target: target,
                    clientX: tx, clientY: ty,
                    pageX: tx, pageY: ty
                });
                ['touchstart', 'touchend'].forEach(function(type) {
                    target.dispatchEvent(new TouchEvent(type, {
                        bubbles: true, cancelable: true,
                        touches: type === 'touchstart' ? [touch] : [],
                        changedTouches: [touch]
                    }));
                });
                target.dispatchEvent(new MouseEvent('click', {
                    bubbles: true, clientX: tx, clientY: ty
                }));
                return 'fallback';
            }
            return 'miss';
        })();
        """;

        webView.evaluateJavaScript(js) { result, error in
            if let r = result as? String {
                DispatchQueue.main.async { [weak self] in
                    if r.starts(with: "hit") {
                        self?.statusLabel.text = "♥ sending likes"
                    } else if r == "fallback" {
                        self?.statusLabel.text = "♥ fallback tap"
                    } else {
                        self?.statusLabel.text = "no target found — navigate to a live"
                    }
                }
            }
        }
    }
}

// MARK: - WKNavigationDelegate

extension AutoLikerViewController: WKNavigationDelegate {
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        urlField.text = webView.url?.absoluteString ?? ""
    }
}

// MARK: - UITextFieldDelegate

extension AutoLikerViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        navigateToURL()
        return true
    }
}
