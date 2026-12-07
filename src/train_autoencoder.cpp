// Encoder-decoder of DMIMSMOTE (Yamak, Saglam & Terzi, 2027) and DeepSMOTE
// (Dablain, Krawczyk & Chawla, 2023).
//
// encoder: z = W2 relu(W1 x + b1) + b2,  decoder: x' = W4 relu(W3 z + b3) + b4
// Both losses are the mean squared reconstruction error of a mini-batch plus a
// permutation loss; the methods differ in what is permuted. Samples are in the
// columns of X.
#include <Rcpp.h>
#include <algorithm>
#include <cmath>
#include <vector>
using namespace Rcpp;

namespace {

typedef std::vector<double> vec;

// parameters with their gradient and the state of the optimizer
struct Parameter {
  vec w, g, s, m;
  explicit Parameter(NumericVector w_)
    : w(w_.begin(), w_.end()), g(w.size(), 0.0), s(w.size(), 0.0), m(w.size(), 0.0) {}

  // smoothing 0.99, eps 1e-8
  void rmsprop(double lr) {
    for (size_t i = 0; i < w.size(); i++) {
      s[i] = 0.99 * s[i] + 0.01 * g[i] * g[i];
      w[i] -= lr * g[i] / (std::sqrt(s[i]) + 1e-8);
      g[i] = 0;
    }
  }

  // beta 0.9 and 0.999, eps 1e-8; t is the number of the step (from 1)
  void adam(double lr, double t) {
    const double c1 = 1 - std::pow(0.9, t), c2 = 1 - std::pow(0.999, t);
    for (size_t i = 0; i < w.size(); i++) {
      m[i] = 0.9 * m[i] + 0.1 * g[i];
      s[i] = 0.999 * s[i] + 0.001 * g[i] * g[i];
      w[i] -= lr * (m[i] / c1) / (std::sqrt(s[i] / c2) + 1e-8);
      g[i] = 0;
    }
  }
};

// fully connected layer, W is n_out x n_in by column
struct Layer {
  int n_in, n_out;
  Parameter W, b;

  explicit Layer(List layer)
    : n_in(as<NumericMatrix>(layer["W"]).ncol()),
      n_out(as<NumericMatrix>(layer["W"]).nrow()),
      W(as<NumericVector>(layer["W"])), b(as<NumericVector>(layer["b"])) {}

  void forward(const vec& in, vec& out) const {
    std::copy(b.w.begin(), b.w.end(), out.begin());
    for (int j = 0; j < n_in; j++) {
      const double v = in[j];
      if (v == 0) continue;
      const double* w = &W.w[(size_t) j * n_out];
      for (int i = 0; i < n_out; i++) out[i] += w[i] * v;
    }
  }

  // g_out: gradient at the output. Adds to the gradient of the parameters and
  // writes the gradient at the input to g_in.
  void backward(const vec& in, const vec& g_out, vec& g_in) {
    for (int i = 0; i < n_out; i++) b.g[i] += g_out[i];
    for (int j = 0; j < n_in; j++) {
      const double v = in[j];
      const double* w = &W.w[(size_t) j * n_out];
      double* g = &W.g[(size_t) j * n_out];
      double s = 0;
      for (int i = 0; i < n_out; i++) {
        g[i] += g_out[i] * v;
        s += w[i] * g_out[i];
      }
      g_in[j] = s;
    }
  }

  List weights() const {
    NumericMatrix W_(n_out, n_in);
    std::copy(W.w.begin(), W.w.end(), W_.begin());
    return List::create(Named("W") = W_, Named("b") = wrap(b.w));
  }
};

void relu(const vec& in, vec& out) {
  for (size_t i = 0; i < in.size(); i++) out[i] = in[i] > 0 ? in[i] : 0;
}

void relu_gradient(const vec& in, vec& g) {
  for (size_t i = 0; i < in.size(); i++) if (!(in[i] > 0)) g[i] = 0;
}

struct Autoencoder {
  std::vector<Layer> L;
  int p, d;
  vec x, h1, a1, z, h2, a2, out, g_x, g_a1, g_a2;

  explicit Autoencoder(List layers) {
    for (int l = 0; l < 4; l++) L.push_back(Layer(as<List>(layers[l])));
    p = L[0].n_in;
    d = L[1].n_out;
    x.resize(p); out.resize(p); g_x.resize(p); z.resize(d);
    h1.resize(L[0].n_out); a1.resize(L[0].n_out); g_a1.resize(L[0].n_out);
    h2.resize(L[2].n_out); a2.resize(L[2].n_out); g_a2.resize(L[2].n_out);
  }

  // latent representation of a sample, in z
  void encode(const double* sample) {
    std::copy(sample, sample + p, x.begin());
    L[0].forward(x, h1);
    relu(h1, a1);
    L[1].forward(a1, z);
  }

  // scale * squared error between the decoded z_in and target; the gradient at
  // z_in is written to g_z_in
  double decode_loss(const vec& z_in, const double* target, double scale, vec& g_z_in) {
    L[2].forward(z_in, h2);
    relu(h2, a2);
    L[3].forward(a2, out);
    double loss = 0;
    for (int j = 0; j < p; j++) {
      const double e = out[j] - target[j];
      loss += scale * e * e;
      out[j] = 2 * scale * e;
    }
    L[3].backward(a2, out, g_a2);
    relu_gradient(h2, g_a2);
    L[2].backward(z_in, g_a2, g_z_in);
    return loss;
  }

  // gradient of the encoder for the sample of the last encode()
  void backward_encoder(const vec& g_z) {
    L[1].backward(a1, g_z, g_a1);
    relu_gradient(h1, g_a1);
    L[0].backward(x, g_a1, g_x);
  }

  void step_rmsprop(double lr) {
    for (Layer& l : L) { l.W.rmsprop(lr); l.b.rmsprop(lr); }
  }

  void step_adam(double lr, double t) {
    for (Layer& l : L) { l.W.adam(lr, t); l.b.adam(lr, t); }
  }

  List result(NumericVector loss) const {
    List fitted(4);
    for (int l = 0; l < 4; l++) fitted[l] = L[l].weights();
    return List::create(Named("layers") = fitted, Named("loss") = loss);
  }
};

// random integer in 0, ..., n - 1
int random_index(int n) {
  return std::min(n - 1, (int) (R::unif_rand() * n));
}

void shuffle(std::vector<int>& v) {
  for (int j = (int) v.size() - 1; j > 0; j--) std::swap(v[j], v[random_index(j + 1)]);
}

std::vector<int> sequence(int n) {
  std::vector<int> v(n);
  for (int i = 0; i < n; i++) v[i] = i;
  return v;
}

}

// DMIMSMOTE: the permutation loss is the reconstruction error after the latent
// coordinates are reordered (one permutation per step, shared by the
// mini-batch). Optimizer: RMSprop. X is already in mini-batch order: every
// consecutive batch_size columns are a mini-batch.
// [[Rcpp::export]]
List train_autoencoder_cpp(NumericMatrix X, List layers, int batch_size,
                           int epochs, double lr) {
  Autoencoder net(layers);
  const int n = X.ncol(), d = net.d;
  vec z_perm(d), g_z(d), g_perm(d);
  NumericVector loss(epochs);

  for (int epoch = 0; epoch < epochs; epoch++) {
    Rcpp::checkUserInterrupt();
    double loss_epoch = 0;
    int n_batch = 0;

    for (int start = 0; start < n; start += batch_size) {
      const int end = std::min(n, start + batch_size);
      const double scale = 1.0 / ((double) net.p * (end - start));
      std::vector<int> sigma = sequence(d);
      shuffle(sigma);

      for (int i = start; i < end; i++) {
        const double* sample = &X(0, i);
        net.encode(sample);
        loss_epoch += net.decode_loss(net.z, sample, scale, g_z);
        for (int j = 0; j < d; j++) z_perm[j] = net.z[sigma[j]];
        loss_epoch += net.decode_loss(z_perm, sample, scale, g_perm);
        for (int j = 0; j < d; j++) g_z[sigma[j]] += g_perm[j];
        net.backward_encoder(g_z);
      }
      net.step_rmsprop(lr);
      n_batch++;
    }
    loss[epoch] = loss_epoch / n_batch;
  }
  return net.result(loss);
}

// DeepSMOTE (Algorithm 1 of the paper): mini-batches contain all classes. For
// the permutation loss a class is selected at random, as many samples as in the
// mini-batch are drawn from it (with replacement if the class is smaller),
// encoded, and decoded in a different order. Optimizer: Adam.
// group: class of every column of X, 0, ..., n_group - 1
// [[Rcpp::export]]
List train_deepsmote_cpp(NumericMatrix X, IntegerVector group, int n_group,
                         List layers, int batch_size, int epochs, double lr) {
  Autoencoder net(layers);
  const int n = X.ncol();
  std::vector<std::vector<int> > members(n_group);
  for (int i = 0; i < n; i++) members[group[i]].push_back(i);
  std::vector<int> order = sequence(n);
  vec g_z(net.d);
  NumericVector loss(epochs);
  double t = 0;

  for (int epoch = 0; epoch < epochs; epoch++) {
    Rcpp::checkUserInterrupt();
    shuffle(order);
    double loss_epoch = 0;
    int n_batch = 0;

    for (int start = 0; start < n; start += batch_size) {
      const int size = std::min(n, start + batch_size) - start;
      const double scale = 1.0 / ((double) net.p * size);

      // reconstruction loss
      for (int i = start; i < start + size; i++) {
        const double* sample = &X(0, order[i]);
        net.encode(sample);
        loss_epoch += net.decode_loss(net.z, sample, scale, g_z);
        net.backward_encoder(g_z);
      }

      // permutation loss
      std::vector<int>& cls = members[random_index(n_group)];
      const int n_cls = (int) cls.size();
      std::vector<int> drawn(size);
      for (int i = 0; i < size; i++) {
        if (n_cls >= size) {
          std::swap(cls[i], cls[i + random_index(n_cls - i)]);
          drawn[i] = cls[i];
        } else {
          drawn[i] = cls[random_index(n_cls)];
        }
      }
      std::vector<int> sigma = sequence(size);
      shuffle(sigma);
      for (int i = 0; i < size; i++) {
        net.encode(&X(0, drawn[sigma[i]]));
        loss_epoch += net.decode_loss(net.z, &X(0, drawn[i]), scale, g_z);
        net.backward_encoder(g_z);
      }

      net.step_adam(lr, ++t);
      n_batch++;
    }
    loss[epoch] = loss_epoch / n_batch;
  }
  return net.result(loss);
}
