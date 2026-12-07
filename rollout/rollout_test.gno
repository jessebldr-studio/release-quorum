package rollout

import (
	"strings"
	"testing"

	"gno.land/p/nt/uassert/v0"
	"gno.land/r/g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e/releasequorum"
)

func TestRealConsumerUsesLiveDecision(cur realm, t *testing.T) {
	const slug = "rollout-integration"
	const release = "v2.0"
	const fingerprint = "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
	const changed = "bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb"
	const evidence = "cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"

	build := address("g1ah5zkz2q8hnkaqkwcgzp0eq23d6ugn85pesxcs")
	reviewer := address("g1ud4wy4730nwq36nkeeyprydvjgnqs4wn5qquex")
	deployer = address("g1k4gjrf788hqe4spc99gcnwkaxaj5asf95utg0e")
	testing.SetRealm(testing.NewUserRealm(deployer))
	releasequorum.RegisterProject(cross(cur), slug, 2, string(build)+","+string(reviewer))
	releasequorum.Propose(cross(cur), slug, release, fingerprint)
	uassert.AbortsWithMessage(t, cur, "release policy has not cleared this exact fingerprint", func() {
		Record(cross(cur), slug, release, fingerprint)
	})

	testing.SetRealm(testing.NewUserRealm(build))
	releasequorum.Approve(cross(cur), deployer, slug, release, fingerprint, evidence)
	testing.SetRealm(testing.NewUserRealm(reviewer))
	releasequorum.Approve(cross(cur), deployer, slug, release, fingerprint, evidence)
	uassert.AbortsWithMessage(t, cur, "submit a direct call from the rollout wallet", func() {
		Record(cross(cur), slug, release, fingerprint)
	})
	testing.SetRealm(testing.NewCodeRealm("gno.land/r/demo/another-consumer"))
	uassert.AbortsWithMessage(t, cur, "submit a direct call from the rollout wallet", func() {
		Record(cross(cur), slug, release, fingerprint)
	})
	testing.SetRealm(testing.NewUserRealm(deployer))
	uassert.AbortsWithMessage(t, cur, "release policy has not cleared this exact fingerprint", func() {
		Record(cross(cur), slug, release, changed)
	})
	Record(cross(cur), slug, release, fingerprint)
	if got := Render(""); !strings.Contains(got, "Cleared now") || !strings.Contains(got, fingerprint) {
		t.Fatalf("consumer must show the authorized receipt, got %s", got)
	}
	uassert.AbortsWithMessage(t, cur, "this rollout already has a receipt", func() {
		Record(cross(cur), slug, release, fingerprint)
	})
	releasequorum.Revoke(cross(cur), slug, release, "failed-check")
	uassert.AbortsWithMessage(t, cur, "release policy has not cleared this exact fingerprint", func() {
		Record(cross(cur), slug, release, fingerprint)
	})
	if got := Render(""); !strings.Contains(got, "Blocked now") || !strings.Contains(got, "rollout recorded at block") {
		t.Fatalf("consumer must show the live block and preserve the historical receipt, got %s", got)
	}
}
