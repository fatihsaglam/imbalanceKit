// Greedy pure and proper class cover used by DatRel.
// Based on f_cover_pcccd() of the rcccd package (F. Saglam), with the same
// result (the number of points each ball covers is counted once, covered
// points are excluded, the first maximum is selected at every step). The
// cover matrix is not built: ball i covers point j when D(j, i) < radii[i]
// (D is symmetric, so column i holds the distances of ball i, which is
// contiguous in memory).
#include <Rcpp.h>
#include <vector>
using namespace Rcpp;

// [[Rcpp::export]]
List cover_pcccd_cpp(double thresh, NumericMatrix D, NumericVector radii) {
  const int n = D.nrow();
  std::vector<int> n_covers(n, 0);
  std::vector<char> covered(n, 0);
  std::vector<int> i_dominant;
  int n_covered = 0;

  for (int i = 0; i < n; i++) {
    const double* col = &D(0, i);
    const double r = radii[i];
    int s = 0;
    for (int j = 0; j < n; j++) s += (col[j] < r);
    n_covers[i] = s;
  }

  while (n_covered < thresh && (int) i_dominant.size() < n) {
    int i_selected = 0;                       // first maximum
    for (int i = 1; i < n; i++) {
      if (n_covers[i] > n_covers[i_selected]) i_selected = i;
    }
    i_dominant.push_back(i_selected + 1);     // R is 1-based

    const double* col = &D(0, i_selected);
    const double r = radii[i_selected];
    for (int j = 0; j < n; j++) {
      if ((col[j] < r || j == i_selected) && !covered[j]) {
        covered[j] = 1;
        n_covered++;
        n_covers[j] = -1;                     // excluded from now on
      }
    }
  }

  return List::create(
    Named("i_dominant") = wrap(i_dominant),
    Named("cover_proportion") = (double) n_covered / n
  );
}
