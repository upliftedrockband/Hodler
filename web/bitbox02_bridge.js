// Minimal browser bridge for the BitBox02.
//
// The official `bitbox02-api` package is a CommonJS package that lazily loads a
// large GopherJS bundle. The Dart side only needs one Promise-returning
// function, so this module loads the library on demand and wraps the pairing
// flow. WebHID must be available (Chromium-based browsers on HTTPS/localhost).
//
// Self-hosted/offline deployments can point HODLER_BITBOX_MODULE_URL at a
// local copy of the ESM bundle before this script runs.

const DEFAULT_MODULE_URL = 'https://esm.sh/bitbox02-api@0.15.1';
const BIP84_FIRST_RECEIVE = getKeypath("m/84'/0'/0'/0/0");
const HID_FILTERS = [{ vendorId: 0x03eb, productId: 0x2403 }];

let apiPromise = null;
let pendingDeviceRequest = null;

function getKeypath(path) {
  return path
    .replace(/^m\//, '')
    .split('/')
    .map((part) => {
      const hardened = part.endsWith("'");
      const value = Number(hardened ? part.slice(0, -1) : part);
      if (!Number.isInteger(value) || value < 0) {
        throw new Error(`Invalid keypath: ${path}`);
      }
      return hardened ? value + 0x80000000 : value;
    });
}

function describe(error) {
  if (!error) return 'Unknown error';
  if (typeof error === 'string') return error;
  return error.message ? String(error.message) : String(error);
}

function failure(code, message) {
  return { error: { code, message: describe(message) } };
}

function loadApi() {
  if (!apiPromise) {
    const moduleUrl = window.HODLER_BITBOX_MODULE_URL || DEFAULT_MODULE_URL;
    apiPromise = import(/* webpackIgnore: true */ moduleUrl).catch((error) => {
      apiPromise = null;
      throw error;
    });
  }
  return apiPromise;
}

// WebHID only shows its device picker while the browser considers the call
// user-activated. This must run synchronously from the click handler, before
// any `await` (including loading the library over the network).
function pickDevice() {
  if (!navigator.hid) {
    return Promise.reject(
      Object.assign(new Error('WebHID is not available in this browser.'), {
        code: 'unsupported',
      }),
    );
  }
  if (!pendingDeviceRequest) {
    try {
      pendingDeviceRequest = navigator.hid.requestDevice({ filters: HID_FILTERS });
    } catch (error) {
      return Promise.reject(error);
    }
  }
  return pendingDeviceRequest;
}

function pickFailure(error) {
  if (error && error.code === 'unsupported') {
    return failure('unsupported', describe(error));
  }
  const message = describe(error);
  if (/permissions policy|cross origin|blocked|disallowed/i.test(message)) {
    return failure('unsupported', message);
  }
  if (error && error.name === 'NotAllowedError') {
    return failure('permission-denied', message);
  }
  return failure('no-device', message);
}

async function readFirstAddress(onPairingCode) {
  const request = pickDevice();
  let devices;
  try {
    devices = await request;
  } catch (error) {
    return pickFailure(error);
  } finally {
    pendingDeviceRequest = null;
  }

  const device = (devices || []).find((candidate) =>
    (candidate.productName || '').includes('BitBox02'),
  );
  if (!device) {
    // Chromium hides HID devices that expose a security-key (FIDO) collection
    // from the chooser unless it runs with --disable-hid-blocklist. The
    // BitBox02 uses that usage page for its U2F interface, so the chooser
    // usually lists it for a moment and then drops it again. No web API can
    // work around this.
    return failure(
      'blocked',
      'The browser did not expose a BitBox02. Chrome and Edge hide ' +
        'security-key HID devices from web pages.',
    );
  }

  let api;
  try {
    api = await loadApi();
  } catch (error) {
    return failure(
      'unavailable',
      `Could not load the BitBox02 library: ${describe(error)}`,
    );
  }

  let client;
  const hid = navigator.hid;
  const originalRequestDevice = hid.requestDevice;
  // bitbox02-api calls requestDevice() again inside connect(). That second
  // call happens after the awaits above, so Chrome would reject it as no
  // longer user-activated. Hand the already-picked device to the library
  // instead, then restore the original method.
  hid.requestDevice = () => Promise.resolve([device]);

  try {
    client = new api.BitBox02API(await api.getDevicePath());

    let attestation;
    await client.connect(
      // Pairing code shown on the device; display it so the user can compare.
      (code) => {
        if (typeof onPairingCode !== 'function') return;
        try {
          onPairingCode(String(code));
        } catch (error) {
          console.error('Pairing code callback failed', error);
        }
      },
      // The device itself asks the user to confirm the pairing code.
      async () => undefined,
      (result) => {
        attestation = result;
      },
      () => {},
      () => {},
    );

    if (attestation === false) {
      return failure('unavailable', 'BitBox02 attestation failed.');
    }

    const address = await client.btcDisplayAddressSimple(
      api.constants.messages.BTCCoin.BTC,
      BIP84_FIRST_RECEIVE,
      api.constants.messages.BTCScriptConfig_SimpleType.P2WPKH,
    );
    if (!address) {
      return failure('no-address', 'The BitBox02 did not return an address.');
    }
    return { addresses: [address] };
  } catch (error) {
    const message = describe(error);
    console.error('BitBox02 connection failed', error);
    if (/pairing rejected/i.test(message)) {
      return failure('pairing-rejected', message);
    }
    if (/not allowed|user gesture|permission/i.test(message)) {
      return failure('permission-denied', message);
    }
    if (/could not establish a connection|not found/i.test(message)) {
      return failure('no-device', message);
    }
    return failure('unavailable', message);
  } finally {
    hid.requestDevice = originalRequestDevice;
    if (client) {
      try {
        client.close();
      } catch (_) {
        // The device may already be disconnected.
      }
    }
  }
}

window.HodlerBitBox = {
  getBitcoinAddress: (onPairingCode) => readFirstAddress(onPairingCode),
};
